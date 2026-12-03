# SysNova Ops — Prueba de Concepto (PoC) para Haak Cybersecurity

Ecosistema SOAR y bitácora operativa **100% gratuito en licencias ($0 MXN)** desplegado en Docker:
**Wazuh** (`:8443`) → **n8n** (`:5678`) → **DFIR-IRIS** (`:8444`) + **GLPI** (`:8080`) + **Haak_Anvil API** (`:8000`).

## Requisitos
- **Docker Desktop** encendido (mínimo **8 GB de RAM** asignados).
- En **macOS con Apple Silicon (M1–M4)**: activar *Settings → General → Use Rosetta for x86_64/amd64 emulation*.

## Instalación Rápida (1 comando)

### En Windows
1. Clona este repositorio.
2. Haz doble clic en **`instalar_windows.bat`** (clona dependencias, configura puertos, certificados y enciende todo).
3. Para uso diario: `.\iniciar_poc.ps1`, `.\detener_poc.ps1` y `.\run_poc_test.ps1`.

### En macOS / Linux
```bash
git clone https://github.com/SysNova-U/SysNova-Ops sysnova-poc
cd sysnova-poc
chmod +x sysnova_mac.sh
./sysnova_mac.sh install
```
---------------------------------------------

*Los reportes se guardan en \sysnova-poc\anvil-api\reports

Wazuh:      https://localhost:8443  (admin / SecretPassword)"
n8n:        http://localhost:5678"
DFIR-IRIS:  https://localhost:8444  (administrator)"
GLPI:       http://localhost:8080   (glpi / glpi)"

## Configuración de APIs y Tokens (única vez, ~3 minutos)

Al instalar la PoC por primera vez, cada equipo genera sus propias llaves locales por seguridad. Solo necesitas obtener **3 tokens** y pegarlos en **n8n**.

### 1. Obtener `IRIS_API_KEY` en DFIR-IRIS
1. Abre **`https://localhost:8444`** *(acepta la advertencia de certificado local: Configuración avanzada → Continuar)*.
2. Inicia sesión con usuario **`administrator`** y la contraseña temporal que mostró el instalador.
   - *Si la cerraste, consúltala de nuevo con:*
     - **Windows:** `docker compose -f .\iris-web\docker-compose.yml logs app | Select-String "create_safe_admin"`
     - **macOS/Linux:** `docker compose -f ./iris-web/docker-compose.yml logs app | grep "create_safe_admin"`
3. Haz clic en tu usuario (esquina superior derecha) → **My settings**.
4. Copia tu **API Key** (`IRIS_API_KEY`).

### 2. Obtener `GLPI_APP_TOKEN` y `GLPI_USER_TOKEN` en GLPI
1. Abre **`http://localhost:8080`** e inicia sesión con **`glpi`** / **`glpi`**.
2. **Activar la API:** ve a **Setup → General → API**, enciende **Enable Legacy REST API** y **Enable login with external token**, y haz clic en **Save**.
3. **Crear `App-Token`:** en esa misma pestaña baja a *API clients* → **Add API client**:
   - **Name:** `SysNova-n8n` | **Active:** `Yes` | **IPv4 address range:** *(dejar vacío)*.
   - Marca **Regenerate** en *Application token* y haz clic en **Add**.
   - Vuelve a abrir `SysNova-n8n` en la lista y copia el **Application token** (`GLPI_APP_TOKEN`).
4. **Crear `User-Token`:** haz clic en tu ícono **`GL`** (esquina superior derecha) → **My settings** → sección *Remote access keys* → marca **Regenerate** en *API token* → **Save** → copia ese valor (`GLPI_USER_TOKEN`).

### 3. Importar flujos y pegar los 3 tokens en n8n
1. Abre **`http://localhost:5678`** y crea tu cuenta local (puede ser un correo ficticio como `admin@sysnova.local`).
2. **Flujo 1 (Alertas Wazuh — HU-01 y HU-02):**
   - Haz clic en **Create Workflow** → menú **`...`** (arriba a la derecha) → **Import from File...** → elige `workflows/flujo_1_wazuh_soar.json`.
   - Abre el nodo **`Configuracion y Normalizacion`** y reemplaza únicamente los textos entre comillas de las primeras 3 líneas por tus tokens:
     - `PEGA_TU_IRIS_API_KEY`
     - `PEGA_TU_GLPI_APP_TOKEN`
     - `PEGA_TU_GLPI_USER_TOKEN`
   - Haz clic en **Save** y enciende el botón **Active / Publish** (arriba a la derecha) para que escuche a Wazuh.
3. **Flujo 2 (Reportes Haak_Anvil):**
   - Crea otro workflow e importa `workflows/flujo_2_haak_anvil.json`.
   - Abre el nodo **`Configuracion Tokens`**, pega los mismos 3 tokens y haz clic en **Save** *(no requiere Publish porque se ejecuta manualmente)*.

### 4. Comprobación rápida
- **Probar Flujo 2 (`Haak_Anvil`):** dentro del Flujo 2 en n8n pulsa **Execute workflow**. Si todos los nodos se ponen en verde, tus 3 tokens quedaron bien configurados y verás los reportes en `anvil-api/reports/`.
- **Probar Flujo 1 (20 eventos reales):** ejecuta `.\run_poc_test.ps1` (Windows) o `./sysnova_mac.sh test` (macOS/Linux) y verifica los resultados en **n8n (Executions)**, **DFIR-IRIS (Manage cases)** y **GLPI (Tickets)**.
*
