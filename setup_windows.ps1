$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root

Write-Host "=== Instalador Automatico SysNova PoC (Windows) ===" -ForegroundColor Cyan

# 1. Validar Docker activo
docker info | Out-Null

# 2. Clonar y configurar Wazuh v4.14.11 (puerto 8443)
if (-not (Test-Path "$Root\wazuh-docker")) {
    Write-Host "`n[1/5] Clonando Wazuh v4.14.11..." -ForegroundColor Yellow
    git clone https://github.com/wazuh/wazuh-docker.git -b v4.14.11 "$Root\wazuh-docker"
}
$WazuhDir = "$Root\wazuh-docker\single-node"
$WazuhCompose = "$WazuhDir\docker-compose.yml"
(Get-Content $WazuhCompose) -replace '443:5601', '8443:5601' | Set-Content -Encoding ascii $WazuhCompose

if (-not (Test-Path "$WazuhDir\config\wazuh_indexer_ssl_certs\root-ca.pem")) {
    Write-Host "[2/5] Generando certificados SSL de Wazuh..." -ForegroundColor Yellow
    Push-Location $WazuhDir
    docker compose -f generate-indexer-certs.yml run --rm generator
    Pop-Location
}

# Inyectar integracion con n8n en wazuh_manager.conf si no existe
$WazuhConf = "$WazuhDir\config\wazuh_cluster\wazuh_manager.conf"
$confText = Get-Content $WazuhConf -Raw
if ($confText -notmatch "sysnova_test\.log") {
    $snippet = Get-Content "$Root\wazuh_integration_snippet.xml" -Raw
    $lastIdx = $confText.LastIndexOf("</ossec_config>")
    $newConf = $confText.Insert($lastIdx, "`n$snippet`n")
    Set-Content -Path $WazuhConf -Value $newConf -Encoding ascii
}

# 3. Clonar y configurar DFIR-IRIS v2.4.29 (puerto 8444)
if (-not (Test-Path "$Root\iris-web")) {
    Write-Host "`n[3/5] Clonando DFIR-IRIS v2.4.29..." -ForegroundColor Yellow
    git clone https://github.com/dfir-iris/iris-web.git "$Root\iris-web"
    Push-Location "$Root\iris-web"
    git checkout v2.4.29
    Copy-Item .env.model .env
    (Get-Content .env) -replace 'INTERFACE_HTTPS_PORT=443', 'INTERFACE_HTTPS_PORT=8444' | Set-Content -Encoding ascii .env
    docker compose pull
    Pop-Location
}

# 4. Encender todo con iniciar_poc.ps1
Write-Host "`n[4/5] Iniciando contenedores (Wazuh, DFIR-IRIS, n8n, GLPI y Haak_Anvil)..." -ForegroundColor Yellow
& "$Root\iniciar_poc.ps1"

# 5. Aplicar configuracion dentro del contenedor Wazuh
Write-Host "`n[5/5] Aplicando integracion Webhook en Wazuh..." -ForegroundColor Yellow
Start-Sleep -Seconds 20
docker cp $WazuhConf single-node-wazuh.manager-1:/var/ossec/etc/ossec.conf
docker exec single-node-wazuh.manager-1 chown root:wazuh /var/ossec/etc/ossec.conf
docker exec single-node-wazuh.manager-1 chmod 660 /var/ossec/etc/ossec.conf
docker exec single-node-wazuh.manager-1 touch /var/log/sysnova_test.log
docker compose -f $WazuhCompose restart wazuh.manager

Write-Host "`n=== INSTALACION COMPLETADA ===" -ForegroundColor Green
Write-Host "Contrasena temporal de DFIR-IRIS (usuario: administrator):" -ForegroundColor Cyan
docker compose -f "$Root\iris-web\docker-compose.yml" logs app | Select-String "create_safe_admin"
Write-Host "`nSolo falta pegar tus tokens de IRIS/GLPI en n8n (ver README.md)." -ForegroundColor Yellow