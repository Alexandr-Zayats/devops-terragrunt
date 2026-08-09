"""
Maintenance-switcher Lambda — Phase 2.

Probes HTTPS endpoints (static SERVICES+BASE_HOST or dynamic Ingress hosts by ALB group),
per-host failure/recovery in SSM, patches maintenance Ingress rules + group.order,
suspends/resumes Flux HelmRelease when any host enters/leaves maintenance.
"""

from __future__ import annotations

import base64
import copy
import json
import logging
import os
import ssl
import tempfile
import urllib.error
import urllib.request
from typing import Any

import boto3
import botocore.auth
import botocore.awsrequest

LOG = logging.getLogger()
LOG.setLevel(logging.INFO)

ALB_GROUP_ANNOTATION = "alb.ingress.kubernetes.io/group.name"
STATE_SCHEMA_VERSION = 2


# ── Config ────────────────────────────────────────────────────────────────────


def _env(name: str, default: str | None = None) -> str | None:
    v = os.environ.get(name)
    return v if v not in (None, "") else default


def _env_int(name: str, default: int) -> int:
    try:
        return int(os.environ.get(name, default))
    except (TypeError, ValueError):
        return default


# ── SSM State ─────────────────────────────────────────────────────────────────


def _default_state_v2() -> dict[str, Any]:
    return {"schema_version": STATE_SCHEMA_VERSION, "hosts": {}}


def _normalize_state(raw: dict[str, Any]) -> dict[str, Any]:
    """Accept v2 shape or migrate legacy global counters to empty v2."""
    if raw.get("schema_version") == STATE_SCHEMA_VERSION and isinstance(raw.get("hosts"), dict):
        return raw
    LOG.info(
        "SSM state migrated from legacy shape to schema_version=%s", STATE_SCHEMA_VERSION
    )
    return _default_state_v2()


def get_state() -> dict[str, Any]:
    ssm = boto3.client("ssm")
    path = _env("SSM_STATE_PATH", "/maintenance-switcher/state")
    try:
        resp = ssm.get_parameter(Name=path)
        return _normalize_state(json.loads(resp["Parameter"]["Value"]))
    except ssm.exceptions.ParameterNotFound:
        return _default_state_v2()
    except Exception as exc:
        LOG.warning("SSM get_state error: %s", exc)
        return _default_state_v2()


def _prune_neutral_hosts(hosts_map: dict[str, Any]) -> None:
    """Remove hosts with all-zero counters to keep SSM state within Standard tier 4096-char limit."""
    neutral = [
        h for h, rec in hosts_map.items()
        if not rec.get("active") and rec.get("fail_count", 0) == 0
    ]
    for h in neutral:
        del hosts_map[h]
    if neutral:
        LOG.info("pruned %d neutral hosts from state: %s", len(neutral), neutral)


def put_state(state: dict[str, Any]) -> None:
    state = dict(state)
    state["schema_version"] = STATE_SCHEMA_VERSION
    _prune_neutral_hosts(state.get("hosts", {}))
    ssm = boto3.client("ssm")
    path = _env("SSM_STATE_PATH", "/maintenance-switcher/state")
    try:
        ssm.put_parameter(Name=path, Value=json.dumps(state), Type="String", Overwrite=True)
    except Exception as exc:
        LOG.error("SSM put_state error: %s", exc)


# ── Service Probes ────────────────────────────────────────────────────────────


def probe(url: str, timeout: int = 5) -> bool:
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE  # internal ALB — private ACM CA not trusted by Lambda
    try:
        with urllib.request.urlopen(url, timeout=timeout, context=ctx) as resp:
            ok = resp.status < 500
            LOG.info("probe url=%s status=%d ok=%s", url, resp.status, ok)
            return ok
    except urllib.error.HTTPError as exc:
        ok = exc.code < 500
        LOG.info("probe url=%s status=%d ok=%s", url, exc.code, ok)
        return ok
    except Exception as exc:
        LOG.warning("probe url=%s error=%s", url, exc)
        return False


def probe_hosts_results() -> dict[str, bool]:
    """Return {hostname: ok} for current discovery list; {} if discovery skipped."""
    timeout = _env_int("PROBE_TIMEOUT", 5)
    mode = (_env("PROBE_DISCOVERY_MODE") or "static").strip().lower()

    if mode == "ingress_group":
        try:
            k8s = K8s()
            hosts = discover_probe_hosts_via_ingress_group(k8s)
        except Exception as exc:
            LOG.warning(
                "PROBE_DISCOVERY_MODE=ingress_group discovery error=%s — no probes", exc
            )
            return {}
        if not hosts:
            LOG.warning("ingress_group discovery found no hosts — no probes")
            return {}
        out = {h: probe(f"https://{h}", timeout) for h in hosts}
        LOG.info("probe_hosts_results ingress_group hosts=%s results=%s", hosts, out)
        return out

    base_host = _env("BASE_HOST", "")
    try:
        services = json.loads(_env("SERVICES", "[]") or "[]")
    except json.JSONDecodeError:
        services = []

    if not services or not base_host:
        LOG.warning("BASE_HOST or SERVICES not configured — no probes")
        return {}

    out = {
        f"{svc}.{base_host}": probe(f"https://{svc}.{base_host}", timeout)
        for svc in services
    }
    LOG.info("probe_hosts_results static hosts=%s results=%s", list(out.keys()), out)
    return out


# ── EKS Token (SigV4 presigned STS) ──────────────────────────────────────────


def get_eks_token(cluster_name: str) -> str:
    session = boto3.session.Session()
    creds = session.get_credentials().get_frozen_credentials()
    region = _env("AWS_REGION", "us-east-1")

    url = f"https://sts.{region}.amazonaws.com/?Action=GetCallerIdentity&Version=2011-06-15"
    request = botocore.awsrequest.AWSRequest(
        method="GET", url=url, headers={"x-k8s-aws-id": cluster_name}
    )
    botocore.auth.SigV4QueryAuth(creds, "sts", region, expires=60).add_auth(request)

    return "k8s-aws-v1." + base64.urlsafe_b64encode(
        request.url.encode()
    ).rstrip(b"=").decode()


# ── K8s Client ────────────────────────────────────────────────────────────────


class K8s:
    def __init__(self) -> None:
        self.endpoint = (_env("EKS_ENDPOINT") or "").rstrip("/")
        cluster_name = _env("EKS_CLUSTER_NAME", "")
        ca_data = _env("EKS_CA_DATA", "")

        self._ca_file = tempfile.NamedTemporaryFile(delete=False, suffix=".crt")
        self._ca_file.write(base64.b64decode(ca_data))
        self._ca_file.flush()

        self.token = get_eks_token(cluster_name)

    def get(self, path: str) -> dict[str, Any]:
        url = f"{self.endpoint}{path}"
        headers = {
            "Authorization": f"Bearer {self.token}",
            "Accept": "application/json",
        }
        ctx = ssl.create_default_context(cafile=self._ca_file.name)
        req = urllib.request.Request(url, headers=headers, method="GET")
        with urllib.request.urlopen(req, context=ctx) as resp:
            return json.loads(resp.read())

    def patch(self, path: str, body: dict, strategic: bool = False) -> dict:
        ctype = (
            "application/strategic-merge-patch+json"
            if strategic
            else "application/merge-patch+json"
        )
        url = f"{self.endpoint}{path}"
        headers = {
            "Authorization": f"Bearer {self.token}",
            "Content-Type": ctype,
            "Accept": "application/json",
        }
        ctx = ssl.create_default_context(cafile=self._ca_file.name)
        req = urllib.request.Request(
            url, data=json.dumps(body).encode(), headers=headers, method="PATCH"
        )
        with urllib.request.urlopen(req, context=ctx) as resp:
            return json.loads(resp.read())


def _hosts_from_ingress(item: dict[str, Any]) -> list[str]:
    hosts: list[str] = []
    for rule in item.get("spec", {}).get("rules") or []:
        h = rule.get("host")
        if h:
            hosts.append(h)
    return hosts


def discover_probe_hosts_via_ingress_group(k8s: K8s) -> list[str]:
    """Collect unique spec.rules[].host from Ingresses in PROBE_INGRESS_GROUP_NAME."""
    group = (_env("PROBE_INGRESS_GROUP_NAME") or "").strip()
    if not group:
        return []

    raw_exclude = (_env("PROBE_EXCLUDE_INGRESS_NAMES") or "").strip()
    exclude_names = {x.strip() for x in raw_exclude.split(",") if x.strip()}

    allow_raw = (_env("PROBE_HOST_SUFFIX_ALLOWLIST") or "").strip()
    allow_suffixes = tuple(x.strip() for x in allow_raw.split(",") if x.strip())

    data = k8s.get("/apis/networking.k8s.io/v1/ingresses")
    seen: set[str] = set()
    ordered: list[str] = []

    for item in data.get("items", []):
        meta = item.get("metadata", {})
        name = meta.get("name", "")
        ann = meta.get("annotations") or {}
        if ann.get(ALB_GROUP_ANNOTATION) != group:
            continue
        if name in exclude_names:
            LOG.info("probe discovery skip ingress name=%s (excluded)", name)
            continue
        for h in _hosts_from_ingress(item):
            if allow_suffixes and not any(h.endswith(s) for s in allow_suffixes):
                continue
            if h not in seen:
                seen.add(h)
                ordered.append(h)

    return ordered


def ingress_api_path() -> str:
    name = _env("INGRESS_NAME", "")
    ns = _env("INGRESS_NAMESPACE", "")
    return f"/apis/networking.k8s.io/v1/namespaces/{ns}/ingresses/{name}"


def get_ingress_document(k8s: K8s) -> dict[str, Any]:
    return k8s.get(ingress_api_path())


def maintenance_canonical_host(k8s: K8s, doc: dict[str, Any] | None = None) -> str:
    env_h = (_env("MAINTENANCE_HOST") or "").strip()
    if env_h:
        return env_h
    ing = doc if doc is not None else get_ingress_document(k8s)
    rules = ing.get("spec", {}).get("rules") or []
    if rules and rules[0].get("host"):
        return rules[0]["host"]
    raise RuntimeError(
        "MAINTENANCE_HOST unset and maintenance ingress has no rules[0].host"
    )


def patch_ingress_hosts(
    k8s: K8s,
    *,
    maintenance_host: str,
    active_hosts: list[str],
    order: int,
) -> None:
    """Rebuild spec.rules from rules[0].http template; tls.hosts aligned if tls exists."""
    doc = get_ingress_document(k8s)
    rules_spec = doc.get("spec", {}).get("rules") or []
    if not rules_spec:
        LOG.error("maintenance ingress has empty spec.rules")
        return
    template_http = rules_spec[0].get("http")
    if not template_http:
        LOG.error("maintenance ingress rules[0] has no http block")
        return

    routed = sorted({maintenance_host, *active_hosts})
    new_rules: list[dict[str, Any]] = [
        {"host": h, "http": copy.deepcopy(template_http)} for h in routed
    ]

    merge_body: dict[str, Any] = {
        "metadata": {
            "annotations": {"alb.ingress.kubernetes.io/group.order": str(order)},
        },
        "spec": {"rules": new_rules},
    }

    tls_orig = doc.get("spec", {}).get("tls")
    if tls_orig:
        tls_new = copy.deepcopy(tls_orig)
        if isinstance(tls_new, list) and tls_new and isinstance(tls_new[0], dict):
            tls_new[0]["hosts"] = list(routed)
        merge_body["spec"]["tls"] = tls_new

    k8s.patch(ingress_api_path(), merge_body, strategic=False)
    LOG.info(
        "ingress patched hosts=%s order=%s name=%s ns=%s",
        routed,
        order,
        _env("INGRESS_NAME"),
        _env("INGRESS_NAMESPACE"),
    )


def set_helmrelease_suspend(k8s: K8s, suspend: bool) -> None:
    name = _env("HELMRELEASE_NAME", "")
    ns = _env("HELMRELEASE_NAMESPACE", "")
    path = f"/apis/helm.toolkit.fluxcd.io/v2/namespaces/{ns}/helmreleases/{name}"
    k8s.patch(path, {"spec": {"suspend": suspend}})
    LOG.info("helmrelease suspend=%s name=%s ns=%s", suspend, name, ns)


def _any_active(hosts_map: dict[str, Any]) -> bool:
    return any(bool(rec.get("active")) for rec in hosts_map.values())


# ── Handler ────────────────────────────────────────────────────────────────────


def lambda_handler(event: dict[str, Any] | None, context: Any) -> dict[str, Any]:
    rid = getattr(context, "aws_request_id", "local")
    LOG.info("invoke request_id=%s", rid)

    failure_threshold = _env_int("FAILURE_THRESHOLD", 3)
    recovery_threshold = _env_int("RECOVERY_THRESHOLD", 3)
    active_order = _env_int("ACTIVE_ORDER", 1)
    default_order = _env_int("DEFAULT_ORDER", 1000)

    state = get_state()
    hosts_map: dict[str, dict[str, Any]] = state.setdefault("hosts", {})
    prev_any_active = _any_active(hosts_map)

    results = probe_hosts_results()
    action = "none"

    if not results:
        put_state(state)
        return {
            "statusCode": 200,
            "body": json.dumps({
                "ok": True,
                "action": "skipped_no_hosts",
                "maintenance_active": prev_any_active,
                "active_hosts": sorted(h for h, r in hosts_map.items() if r.get("active")),
                "request_id": rid,
            }),
        }

    discovered = set(results.keys())

    for host, ok in results.items():
        rec = hosts_map.setdefault(
            host, {"fail_count": 0, "recover_count": 0, "active": False}
        )
        if not ok:
            rec["fail_count"] = int(rec.get("fail_count", 0)) + 1
            rec["recover_count"] = 0
            if rec["fail_count"] >= failure_threshold and not rec.get("active"):
                rec["active"] = True
                LOG.info("host=%s entered maintenance (fail threshold)", host)
        else:
            rec["recover_count"] = int(rec.get("recover_count", 0)) + 1
            rec["fail_count"] = 0
            if rec["recover_count"] >= recovery_threshold and rec.get("active"):
                rec["active"] = False
                LOG.info("host=%s left maintenance (recovery threshold)", host)

    for stale in list(hosts_map.keys()):
        if stale not in discovered:
            del hosts_map[stale]

    active_hosts = sorted(h for h, rec in hosts_map.items() if rec.get("active"))
    new_any_active = len(active_hosts) > 0

    k8s = K8s()
    doc = get_ingress_document(k8s)
    canonical = maintenance_canonical_host(k8s, doc)

    if new_any_active and not prev_any_active:
        set_helmrelease_suspend(k8s, suspend=True)
        action = "maintenance_on"

    patch_ingress_hosts(
        k8s,
        maintenance_host=canonical,
        active_hosts=active_hosts,
        order=active_order if new_any_active else default_order,
    )

    if prev_any_active and not new_any_active:
        set_helmrelease_suspend(k8s, suspend=False)
        action = "maintenance_off"

    put_state(state)

    return {
        "statusCode": 200,
        "body": json.dumps({
            "ok": True,
            "action": action,
            "maintenance_active": new_any_active,
            "active_hosts": active_hosts,
            "hosts": hosts_map,
            "probe_results": results,
            "request_id": rid,
        }),
    }
