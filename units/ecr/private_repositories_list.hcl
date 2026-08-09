locals {
  private_repositories = [
    {
      name            = "tools/admin-gateway/api"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/admin-gateway/web"
      repository_tags = { Project = "tools" }
    },
    {
      name                    = "kaniko-cache"
      create_lifecycle_policy = false
      repository_tags         = { Project = "tools" }
    },
    {
      name            = "api/iris"
      repository_tags = { Project = "api" }
    },
    {
      name            = "api/heimdall"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "api/cursust"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/autotest"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/geo-backend"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "betting/frontend"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/wazuh-agent"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/statsd"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/secret-generator"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/php-fpm"
      repository_tags = { Project = "services" }
    },
    {
      name            = "services/frankenphp"
      repository_tags = { Project = "services" }
    },
    {
      name            = "services/sonar"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/openvpn"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/fluentd"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/lighthouse"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/atlas-app"
      repository_tags = { Project = "services" }
    },
    {
      name            = "services/atlas-server"
      repository_tags = { Project = "services" }
    },
    {
      name            = "services/sftp-client"
      repository_tags = { Project = "services" }
    },
    {
      name            = "tools/memcached"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/phpmyadmin"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/rabbitmq"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/redis"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "wg/frontend"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "wg/backend"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "api/notifications"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "cms/console"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "cms/migration"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "cms/frontend"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "cms/rest"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "cms/backend"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "cms/api"
      repository_tags = { Project = "cms" }
    },
    {
      name            = "frontend/betting"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/mysql"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/base"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/nginx"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/gradle"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "services/eclipse-temurin"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/php"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "tools/node"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "frontend/nuxt"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "frontend/websockets"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "allure/api"
      repository_tags = { Project = "tools" }
    },
    {
      name            = "allure/ui"
      repository_tags = { Project = "tools" }
    },
    {
      name                    = "allure/reports"
      create_lifecycle_policy = false
      repository_tags         = { Project = "tools" }
    },
    {
      name                    = "runner/pytest"
      create_lifecycle_policy = false
      repository_tags         = { Project = "tools" }
    },
    {
      name                    = "runner/docker"
      create_lifecycle_policy = false
      repository_tags         = { Project = "tools" }
    },
    {
      name                    = "betting/betting-tournaments-blacklist-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-sport-event-stat-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-mapper-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/acl-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/acl-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/audit-log-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/b2b-widget-auth-token-generator-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/bet-insurance-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/bet-insurance-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-ad-integration-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-arbitrage-go-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-async-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-banner-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-bet-indexer-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-bet-statistics-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-mapper-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-mapper-sv-map-br-ses"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-mts-integration-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-uof-integration"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-hub-feed-proxy-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-hub-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-indexer-redis"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-indexer-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-entity-slug-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-event-bus-json-proxy-sv-json-converter-consume-subscription"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-favorites-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-featured-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-freebet-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-freebet-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-graphql-server-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-integration-router-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-markets-priorities-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-markets-priorities-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-markets-tabs-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-markets-tabs-sv-markets-tabs-compiler"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-odd-history-envoy"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-history-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-limit-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-limit-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-mapper-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-predictions-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-processor-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-processor-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-promo-banner-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-public-b2b-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-public-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-public-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-shadow-competitors-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-shadow-competitors-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-shared-resource-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-slip-tracker-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-slip-tracker-sv-slip-consumer-1"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-sport-event-limit-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-sport-event-stat-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-stake-suggester-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-static-releas"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-sv-delete-image-consume"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-sv-ev-bus-consume"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-sv-upload-image-consume"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-wl-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-wl-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-token-manager-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-top-sport-event-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-top-sport-event-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-top-tournament-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-tournament-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-tournament-wl-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-tournaments-blacklist-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-wl-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/binary-storage-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/bo-graphql-gateway-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/bo-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/callback-sender-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/consistent-consumer-autoscaler"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/crm-integration-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/currency-rate-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/express-generator-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/express-generator-sv-consumer"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/feed-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/fixture-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/gql-service-descriptor-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/graphql-federation-transformer-proxy-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/internal-mailer"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/k8s-acl-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/personalized-ranking-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/private-gql-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/provider-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/ranking-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/ranking-weight-provider-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/regional-bet-sum-ranking-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/sport-event-compiler-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/sport-event-envoy"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/sport-event-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/sport-event-sync-tool-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/super-stream-state-sv-watchdog"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/team-stat-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/tournament-stat-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/user-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/transifex-transifex-delivery"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/transifex-delivery"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-ad-integration-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-processor-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/super-stream-state-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-bet-indexer-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-event-bus-json-proxy-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-tournament-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-betradar-uof-integration-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-hub-sv-fpm-nginx"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-hub-sv-swoole-nginx"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-favorites-sv-nginx"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-limit-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/sport-event-market-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-static-release-sv"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-team-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-freebet-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-data-indexer-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-player-history-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/bet-insurance-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-graphql-server-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-top-tournament-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/betting-sport-event-limit-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/currency-rate-sv-front"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    },
    {
      name                    = "betting/nullmailer"
      create_lifecycle_policy = false
      repository_tags         = { Project = "betting" }
    }
  ]
}
