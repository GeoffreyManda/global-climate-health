from pathlib import Path
import json,subprocess,hashlib,concurrent.futures
d=json.load(open('data/spray.json'))
def fetch(i):
 k=i['key']
 if not ('IRS_Illovo' in k or k in ['expected_population.csv','Malaria_reformatted_14-18.csv','Nchalo_met_data_1999_2019.csv','illovo_analysis_control_21_01_2024.R']):return
 p=Path('data')/k
 if not p.exists():subprocess.run(['curl','-fsSL','--retry','2',i['links']['self'],'-o',str(p)],check=True)
 assert 'md5:'+hashlib.md5(p.read_bytes()).hexdigest()==i['checksum']
with concurrent.futures.ThreadPoolExecutor(3) as e:list(e.map(fetch,d['files']))
