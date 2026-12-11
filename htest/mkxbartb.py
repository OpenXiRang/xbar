"""xbar testbench parameter generator."""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
out.mkdir(parents=True, exist_ok=True)
k = (json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}).get("knobs", {})
aw = int(k.get("aw", 8))
dw = int(k.get("dw", 32))

(out / "XbarCfg.bsv").write_text(
    "package XbarCfg;\n\n"
    f"typedef {aw} AW;\n"
    f"typedef {dw} DW;\n\n"
    "endpackage\n", encoding="utf-8")
