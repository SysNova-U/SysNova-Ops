\# SysNova — Prueba de Concepto (PoC) para Haak Cybersecurity



Repositorio reproducible de la Prueba de Concepto del equipo \*\*SYSNOVA\*\* (UVM — Diseño y Gestión de Sistemas).

Valida las historias de usuario \*\*HU-01\*\* y \*\*HU-02\*\* mediante un ecosistema 100% gratuito en licencias ($0 MXN) desplegado de forma aislada en Docker:



\- \*\*Wazuh v4.14.11\*\* (`https://localhost:8443`): SIEM/XDR que detecta eventos de seguridad y envía alertas JSON vía Webhook (`shuffle`).

\- \*\*n8n Community\*\* (`http://localhost:5678`): SOAR que normaliza alertas, descarta eventos con severidad `< 7`, suprime duplicados en ventanas de 60 segundos y orquesta las APIs.

\- \*\*DFIR-IRIS v2.4.29\*\* (`https://localhost:8444`): Bitácora auditable y gestión de incidentes (sustituto 100% Open Source LGPL-3.0 de TheHive comercial).

\- \*\*GLPI + MySQL 8.4\*\* (`http://localhost:8080`): Mesa de ayuda ITSM que crea tickets vinculados automáticamente al ID de cada caso en DFIR-IRIS.

\- \*\*Haak\_Anvil API\*\* (`http://localhost:8000`): Microservicio FastAPI que ejecuta la herramienta oficial Open Source de Haak (`Apache-2.0`) para generar reportes `HTML`, `DOCX` y `JSON` enriquecidos con NVD CVSS/EPSS.



\---



\## Estructura del Repositorio



\- `core/docker-compose.yml`: Levanta n8n, GLPI y MySQL 8.4.

\- `anvil-api/`: Contenedor Python (`Dockerfile`, `app.py`, `docker-compose.yml`) con `Haak\_Anvil` y carpeta `reports/` compartida con Windows.

\- `workflows/flujo\_1\_wazuh\_soar.json`: Flujo n8n para HU-01 y HU-02 (Wazuh → Filtro/Deduplicación → DFIR-IRIS → GLPI).

\- `workflows/flujo\_2\_haak\_anvil.json`: Flujo n8n Extra 2 (Generación de reporte `Haak\_Anvil` → DFIR-IRIS → GLPI).

\- `wazuh\_integration\_snippet.xml`: Bloque de configuración que se agrega al final de `wazuh\_manager.conf`.

\- `iniciar\_poc.ps1` / `detener\_poc.ps1`: Scripts de 1 clic para encender y apagar todo el laboratorio.

\- `run\_poc\_test.ps1`: Script de validación controlada que inyecta 20 eventos reales (12 bajos, 6 críticos únicos y 2 duplicados).



\---



\## Requisitos Previos (Windows)



1\. \*\*Git\*\* instalado.

2\. \*\*WSL 2\*\* activado (`wsl --install` en PowerShell como administrador y reiniciar).

3\. \*\*Docker Desktop\*\* instalado con motor WSL 2 activo (`Engine running`).

4\. Mínimo \*\*8 GB de RAM libres\*\* y \*\*15 GB de espacio en disco\*\*.



\---



\## Guía de Instalación Paso a Paso para el Equipo



\### 1. Clonar este repositorio y los servicios base

Abre PowerShell en la carpeta donde quieras trabajar (ej. `C:\\sysnova-poc` o `X:\\sysnova-poc`):



```powershell

git clone URL\_DE\_TU\_REPOSITORIO\_AQUI sysnova-poc

cd sysnova-poc



\# Clonar Wazuh v4.14.11 y cambiar puerto a 8443

git clone \[https://github.com/wazuh/wazuh-docker.git](https://github.com/wazuh/wazuh-docker.git) -b v4.14.11

cd wazuh-docker\\single-node

(Get-Content docker-compose.yml) -replace '443:5601', '8443:5601' | Set-Content -Encoding ascii docker-compose.yml

docker compose -f generate-indexer-certs.yml run --rm generator

cd ..\\..



\# Clonar DFIR-IRIS v2.4.29 y cambiar puerto a 8444

git clone \[https://github.com/dfir-iris/iris-web.git](https://github.com/dfir-iris/iris-web.git)

cd iris-web

git checkout v2.4.29

Copy-Item .env.model .env

(Get-Content .env) -replace 'INTERFACE\_HTTPS\_PORT=443', 'INTERFACE\_HTTPS\_PORT=8444' | Set-Content -Encoding ascii .env

docker compose pull

cd ..

