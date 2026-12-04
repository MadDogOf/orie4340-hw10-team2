"""Write AMPL assignments for a saved solution. Inactive names are skipped."""

import json
import os
from pathlib import Path

source = os.environ.get("WARM", "results/HW10.sol.json")
solution = json.loads(Path(source).read_text())
lines = []
for key, qty in solution.get("quantity", {}).items():
    operation, day = key.split("|", 1)
    lines.append(
        "if ('%s', '%s') in ACTIVE then {\n"
        "  let Execute['%s', '%s'] := %s;\n"
        "}" % (day, operation, day, operation, qty)
    )
Path("results/warm_lets.run").write_text("\n".join(lines) + "\n")
print("warm start from %s: %s assignments" % (source, len(lines)))
