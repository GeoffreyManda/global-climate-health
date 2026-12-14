"""Offline release checks. No external records or credentials are required."""
import ast
import csv
import re
import subprocess
from pathlib import Path

def read(path):
    with open(path, encoding="utf-8-sig") as src:
        return list(csv.DictReader(src))

def check(condition, message):
    if not condition:
        raise ValueError(message)

paths = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
for name in filter(None, paths):
    p = Path(name)
    check(not p.is_symlink() and p.is_file(), name)
    check(not {"data", "inputs", ".claude"} & set(p.parts), name)
    check(p.suffix not in {".eml", ".zip", ".dta", ".gz", ".log", ".rds"}, name)
    text = p.read_text(encoding="utf-8-sig")
    if p.suffix == ".py":
        ast.parse(text, filename=name)
    if p.suffix == ".sh":
        subprocess.run(["bash", "-n", name], check=True)
    if p.suffix == ".md":
        for href in re.findall(r'\]\(([^)]+)\)',text):
            if not href.startswith(("http:", "https:", "#")):
                check((p.parent / href.split("#")[0]).exists(), f"{name} -> {href}")

areas = read("results/study_by_area.csv")
check(len({(r["iso3"],r["study"]) for r in areas})==6000, "Area duplicates")
check(len({r["iso3"] for r in areas})==250, "Area count")
sim = [r for i in range(1,7) for r in read(f"results/M{i}_simulation.csv")]
check(len(sim)==90 and len({(r["study"],r["scenario"]) for r in sim})==19, "Simulation coverage")
check(all(int(r["runs"])==1000 for r in sim), "Replication count")
bands = read("interventions/results/F1_example_bands.csv")
check(len(bands)==len({(r["example_city"],r["model"],r["q"]) for r in bands})==400,"Bands")
for r in bands:
    check(abs(float(r["total"])-float(r["lower_band"])-float(r["upper_band"]))<1e-8,"Heat totals")
sweden = read("interventions/results/E2_publication.csv")
for col,count in [("metadata_had",14),("period_had",7)]:
    check(sum(round(float(r[col]),1)==float(r["paper_had"]) for r in sweden)==count,col)
pairs = read("interventions/results/E1_pairs.csv")
check(len(pairs)==140 and len({(r["dep_b"],r["date"]) for r in pairs})==82,"French decisions")
delta = sum(1e5*(int(r["deaths_a"])/float(r["population_a"])-int(r["deaths_b"])/float(r["population_b"])) for r in pairs)/len(pairs)
check(abs(delta-float(read("interventions/results/E1_contrasts.csv")[0]["delta"]))<1e-8,"French contrast")
plans = read("interventions/results/F4_priority.csv")
check(len(plans)==144 and all(int(r["used"])<=int(r["capacity"]) for r in plans),"Campaign limits")
print("Checked 250 areas, 19 scenarios, 400 band totals, European estimates, French pairs and campaign capacities.")
