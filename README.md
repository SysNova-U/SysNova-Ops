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

