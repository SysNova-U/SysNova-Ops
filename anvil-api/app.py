import json
import subprocess
from datetime import datetime
from pathlib import Path
from fastapi import FastAPI, Body

app = FastAPI(title="SysNova - Haak Anvil API")
REPORTS_DIR = Path("/app/reports")
REPORTS_DIR.mkdir(parents=True, exist_ok=True)

SAMPLE_NMAP_XML = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE nmaprun>
<nmaprun scanner="nmap" args="nmap -sV -oX scan.xml 192.168.10.25" start="1764691200" version="7.94">
  <host>
    <status state="up" reason="syn-ack"/>
    <address addr="192.168.10.25" addrtype="ipv4"/>
    <hostnames><hostname name="srv-pagos.haak-demo.local" type="PTR"/></hostnames>
    <ports>
      <port protocol="tcp" portid="22">
        <state state="open" reason="syn-ack"/>
        <service name="ssh" product="OpenSSH" version="7.4" extrainfo="CVE-2018-15473"/>
      </port>
      <port protocol="tcp" portid="80">
        <state state="open" reason="syn-ack"/>
        <service name="http" product="Apache httpd" version="2.4.49" extrainfo="CVE-2021-41773"/>
      </port>
      <port protocol="tcp" portid="3306">
        <state state="open" reason="syn-ack"/>
        <service name="mysql" product="MySQL" version="5.7.33"/>
      </port>
    </ports>
  </host>
</nmaprun>
"""

SAMPLE_ENGAGEMENT = """id: HK-2026-POC-001
client:
  name: Cliente Demo FinTech MX
  contact: ciso@fintech-demo.mx
scope: "Perimetro externo + servidor de pagos (PoC SysNova)"
methodology: PTES
period:
  start: 2026-12-01
  end: 2026-12-05
analyst: Equipo SysNova (PoC Haak)
language: es-MX
"""

@app.get("/health")
def health():
    return {"status": "ok", "tool": "Haak_Anvil"}

@app.post("/generate-report")
def generate_report(payload: dict = Body(default={})):
    ts = datetime.now().strftime("%Y%m%d_%H%M%S")
    work_dir = REPORTS_DIR / f"run_{ts}"
    work_dir.mkdir(parents=True, exist_ok=True)

    xml_path = work_dir / "scan.xml"
    eng_path = work_dir / "engagement.yaml"
    xml_path.write_text(payload.get("nmap_xml", SAMPLE_NMAP_XML), encoding="utf-8")
    eng_path.write_text(SAMPLE_ENGAGEMENT, encoding="utf-8")

    use_enrich = payload.get("enrich", True)
    base_flags = ["haak-anvil", "nmap", str(xml_path), "-e", str(eng_path)]
    if use_enrich:
        base_flags.append("--enrich")

    outputs = {}
    for fmt, ext in [("json", "json"), ("html", "html"), ("docx", "docx")]:
        out_file = work_dir / f"reporte_haak.{ext}"
        cmd = base_flags + ["-f", fmt, "-o", str(out_file)]
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
        if res.returncode != 0 and use_enrich:
            # Respaldo sin enriquecimiento remoto si NVD no responde a tiempo
            fallback_cmd = ["haak-anvil", "nmap", str(xml_path), "-e", str(eng_path), "-f", fmt, "-o", str(out_file)]
            res = subprocess.run(fallback_cmd, capture_output=True, text=True, timeout=60)
        outputs[fmt] = {"ok": res.returncode == 0, "file": str(out_file), "stderr": res.stderr.strip()}

    json_data = {}
    json_file = work_dir / "reporte_haak.json"
    if json_file.exists():
        json_data = json.loads(json_file.read_text(encoding="utf-8"))

    return {
        "run_id": f"run_{ts}",
        "reports_folder_windows": f"anvil-api/reports/run_{ts}",
        "files": outputs,
        "bundle": json_data,
    }