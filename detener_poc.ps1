$Root = $PSScriptRoot
docker compose -f "$Root\anvil-api\docker-compose.yml" stop
docker compose -f "$Root\core\docker-compose.yml" stop
docker compose -f "$Root\iris-web\docker-compose.yml" stop
docker compose -f "$Root\wazuh-docker\single-node\docker-compose.yml" stop
Write-Host "Contenedores detenidos y RAM liberada (datos conservados)." -ForegroundColor Yellow