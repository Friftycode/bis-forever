import sys, json
sys.argv = [sys.argv[0], sys.argv[1], sys.argv[2]]
import build_raid as B   # runs the build too; reuses its scoring

for spec in B.SPECS:
    for g in spec["gear"]:
        rows = []
        for e in g["items"]:
            it = B.DB.get(e["id"])
            sc = B.score(spec, it, g["slot"]) if it else None
            rows.append((e["tag"], e["name"], sc, bool(it and not it["stats"])))
        known = [r for r in rows if r[2] is not None and not r[3]]
        if not known:
            continue
        best = max(known, key=lambda r: r[2])
        nb = 2 if g["slot"] in ("Rings", "Trinkets") else 1
        bis = [r for r in rows if r[0] == "BiS"]
        for r in bis:
            if r[2] is not None and not r[3] and best[2] > 0 and r[2] < best[2] * 0.85 and best[0] != "BiS":
                print(f"{spec['key']:18} {g['slot']:10} BiS {r[1]} ({r[2]}) < {best[1]} ({best[2]}, {best[0]})")
