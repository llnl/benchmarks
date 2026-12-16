import csv
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.ticker import FormatStrFormatter


data_file = Path(__file__).parent / "data" / "remhos_d3o1_weak_rocm.csv"
with data_file.open(newline="") as stream:
    rows = list(csv.DictReader(stream))

nodes = [int(row["Nodes"]) for row in rows]
fom_per_gpu = [float(row["FOM/GPU"]) for row in rows]

fig, ax = plt.subplots(figsize=(12, 5.6))
ax.plot(
    nodes,
    fom_per_gpu,
    color="#00ad55",
    marker="o",
    label="FOM/GPU",
)
ax.set_title("Remhos: Weak 3d with o1, epm=1835008")
ax.set_xlabel("Nodes")
ax.set_ylabel("FOM/GPU\n[megadofs x time steps / second / GPU]")
ax.set_xscale("log", base=2)
ax.set_xticks(nodes)
ax.xaxis.set_major_formatter(FormatStrFormatter("%d"))
ax.set_ylim(200, 400)
ax.yaxis.set_major_formatter(FormatStrFormatter("%.2E"))
ax.grid(True, alpha=0.35)
ax.legend(loc="upper left", frameon=False)
fig.tight_layout()
fig.savefig(Path(__file__).parent / "plots" / "remhos_d3o1_weak_rocm.png", dpi=150)
plt.close(fig)
