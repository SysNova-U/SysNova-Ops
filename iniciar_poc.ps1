$Root = $PSScriptRoot
Write-Host "Aplicando vm.max_map_count en WSL 2..." -ForegroundColor Cyan
wsl -d docker-desktop sysctl -w vm.max_map_count=262144

docker compose -f "$Root\wazuh-docker\single-node\docker-compose.yml" up -d
docker compose -f "$Root\iris-web\docker-compose.yml" up -d
docker compose -f "$Root\core\docker-compose.yml" up -d
docker compose -f "$Root\anvil-api\docker-compose.yml" up -d --build

Write-Host "`nTodo encendido. Abre en tu navegador:" -ForegroundColor Green
Write-Host " - Wazuh:      https://localhost:8443  (admin / SecretPassword)"
Write-Host " - n8n:        http://localhost:5678"
Write-Host " - DFIR-IRIS:  https://localhost:8444  (administrator)"
Write-Host " - GLPI:       http://localhost:8080   (glpi / glpi)"
Write-Host " - Haak_Anvil: http://localhost:8000/health"