"""Fetch and verify only the public hypothetical example, never network records."""
from pathlib import Path
import json,hashlib,subprocess
root=Path('data/review')
root.mkdir(parents=True,exist_ok=True)
repo='anavica/mcc_ccattr_NCC'
commit='5f719165ec26fa7c8913736af9ffc2067660d516'
def fetch(name,url):
 p=root/name
 if not p.exists():subprocess.run(['curl','-fsSL','--retry','2',url,'-o',str(p)],check=True)
 return p.read_bytes()
tree=json.loads(fetch('mcc_ccattr_NCC.json',f'https://api.github.com/repos/{repo}/git/trees/{commit}?recursive=1'))
assert tree['sha']==commit
for item in tree['tree']:
 n=item['path']
 if n.endswith(('.R','.RData')):
  d=fetch(('mcc_ccattr_NCC_' if n.endswith('.R') else '')+n,f'https://raw.githubusercontent.com/{repo}/{commit}/{n}')
  assert hashlib.sha1(b'blob '+str(len(d)).encode()+b'\0'+d).hexdigest()==item['sha']
