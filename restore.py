"""Install the published aggregate tables into a clean checkout."""
import hashlib
from io import BytesIO
from pathlib import Path
import sys
import urllib.request
import zipfile

root = Path(__file__).resolve().parent
digest, name = (root / "aggregate-results.sha256").read_text().split()
url = "https://github.com/GeoffreyManda/global-climate-health/releases/download/v1.0.0/" + name
if len(sys.argv) > 1:
    payload = Path(sys.argv[1]).read_bytes()
else:
    with urllib.request.urlopen(url, timeout=90) as response:
        payload = response.read()
if hashlib.sha256(payload).hexdigest() != digest:
    raise SystemExit("Unexpected release checksum")
with zipfile.ZipFile(BytesIO(payload)) as archive:
    entries = {}
    for member in archive.namelist():
        p = root / member
        if p.resolve() != p or root not in p.parents or p.suffix not in {".csv", ".txt", ".json"}:
            raise SystemExit("Unexpected release path")
        content = archive.read(member)
        if p.exists() and p.read_bytes() != content:
            raise SystemExit(f"Local changes found in {member}. Use a fresh checkout.")
        entries[p] = content
    for p, content in entries.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        if not p.exists():
            with p.open("xb") as target:
                target.write(content)
print(f"Verified {len(entries)} release files.")
