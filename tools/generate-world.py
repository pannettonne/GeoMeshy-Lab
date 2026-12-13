#!/usr/bin/env python3
"""Generate a GeoMeshy world from an explicit, reusable route manifest."""
import json, math, pathlib, re, sys
def generate(data):
    if data.get("schema") != 1: raise ValueError("Unsupported schema")
    radius = data["radius"]
    seed = data["seed"]
    stages = data["stages"]
    if type(radius) is not int or not 15 <= radius <= 80 or type(seed) is not int: raise ValueError("Invalid world parameters")
    if not 2 <= len(stages) <= 12: raise ValueError("Expected 2–12 stages")
    ids=set()
    for s in stages:
        if not re.fullmatch(r"[a-z][a-z0-9_-]*",s["id"]) or s["id"] in ids: raise ValueError("Invalid or duplicate stage id")
        ids.add(s["id"])
        if any(type(s[k]) not in (int,float) or not math.isfinite(s[k]) for k in ("x","z")) or math.hypot(s["x"],s["z"]) > radius-7: raise ValueError("Stage outside safe terrain")
    for i,s in enumerate(stages):
        for other in stages[:i]:
            if math.hypot(s["x"]-other["x"],s["z"]-other["z"]) < 9: raise ValueError("Stages too close")
    lines=[f'const SEED = {seed};', 'fn put(isl,m,x,z,rot,scale) { m.scale(scale).rotate("y",rot).move(x,isl.height(x,z)-0.05,z) }','fn build() {', f' let isl = scenery::island({seed},{radius});']
    for s in stages: lines.append(f' isl.add_flat({s["x"]},{s["z"]},4);')
    for a,b in zip(stages,stages[1:]):
        mx=(a["x"]+b["x"])/2; mz=(a["z"]+b["z"])/2 + (3 if a["x"]<b["x"] else -3)
        lines.append(f' isl.add_path([[{a["x"]},{a["z"]}],[{mx},{mz}],[{b["x"]},{b["z"]}]]);')
    lines.append(' let parts=[isl.ground(),isl.cliffs(),isl.water()];')
    for i,s in enumerate(stages):
        x=s["x"]; z=s["z"]; bx=x+(3 if x>=0 else -3)
        lines.append(f' parts.push(put(isl,arch::house({seed+i+1}).named("{s["id"]}_landmark"),{bx},{z},0,0.65));')
    lines += [' let r=rng(98);', ' for k in 0..36 {', '  let a=k*2.0*PI()/36.0;', f'  let d=r.range({radius-5}.0,{radius-3}.0);', '  let x=cos(a)*d; let z=sin(a)*d;', '  if !isl.inside(x,z,2) { continue; }', '  let m=if k%2==0 {scenery::pine(100+k)} else {scenery::tree(100+k)};', '  parts.push(put(isl,m.named("tree_"+k.to_string()),x,z,r.range(0,360),0.7));', ' }', ' join(parts)', '}']
    return "\n".join(lines)+"\n"
if __name__=="__main__":
    data=json.loads(pathlib.Path(sys.argv[1]).read_text())
    target=pathlib.Path(sys.argv[2]);target.parent.mkdir(parents=True,exist_ok=True);target.write_text(generate(data))
