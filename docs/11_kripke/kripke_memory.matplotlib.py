import csv
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.ticker import FormatStrFormatter


data_file = Path(__file__).parent / "data" / "kripke_memory_usage_rocm.csv"
with data_file.open(newline="") as stream:
    rows = list(csv.DictReader(stream))

nodes = [int(row["Total Problem Size"]) / 1.0e5 for row in rows]
node_memory = [float(row["Node Memory (GB)"]) for row in rows]

fig, ax = plt.subplots(figsize=(12, 5.6))
ax.plot(
    nodes,
    node_memory,
    color="#00ad55",
    marker="o",
    label="Node Memory (GB)",
)
ax.set_title("Kripke: El Capitan Memory Usage (GB) for 1-Node (4 GPUs)")
ax.set_xlabel(r"Total Problem Size ($\times 10^5$)")
ax.set_ylabel("Node Memory (GB)")
ax.set_xticks(nodes)
ax.xaxis.set_major_formatter(FormatStrFormatter("%.2f"))
plt.setp(ax.get_xticklabels(), rotation=45, ha="right", rotation_mode="anchor")
ax.set_ylim(0, 450)
ax.yaxis.set_major_formatter(FormatStrFormatter("%.2f"))
ax.grid(True, alpha=0.35)
ax.legend(loc="upper left", frameon=False)
fig.tight_layout()
fig.savefig(Path(__file__).parent / "plots" / "kripke_memory_usage_rocm.png", dpi=150)
plt.close(fig)
