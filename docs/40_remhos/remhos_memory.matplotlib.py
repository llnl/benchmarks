import csv
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.ticker import FormatStrFormatter


def load_memory_data(filename):
    with (Path(__file__).parent / "data" / filename).open(newline="") as stream:
        rows = list(csv.DictReader(stream))
    return (
        [int(row["epm"]) for row in rows],
        [float(row["Node Memory (GB)"]) for row in rows],
    )


problem1_n, problem1_memory = load_memory_data(
    "remhos_d3o2_memory_usage_rocm.csv"
)
problem2_n, problem2_memory = load_memory_data(
    "remhos_d3o1_memory_usage_rocm.csv"
)

fig, ax = plt.subplots(figsize=(12, 5.6))
ax.plot(
    problem1_n,
    problem1_memory,
    color="#00ad55",
    marker="o",
    label="3D Cubic",
)
ax.plot(
    problem2_n,
    problem2_memory,
    color="#0072b2",
    marker="s",
    label="3D Quadratic",
)
ax.set_title("Remhos: El Capitan Memory Usage on 1 Node (4 GPUs)")
ax.set_xlabel("epm")
ax.set_ylabel("Node Memory (GB)")
ax.set_xticks(sorted(set(problem1_n + problem2_n)))
ax.xaxis.set_major_formatter(FormatStrFormatter("%d"))
x_tick_labels = ax.get_xticklabels()
plt.setp(x_tick_labels, rotation=45, ha="right", rotation_mode="anchor")
for label in x_tick_labels:
    label.set_fontsize(label.get_fontsize() * 0.85)
ax.set_ylim(0, 250)
ax.yaxis.set_major_formatter(FormatStrFormatter("%.2f"))
ax.grid(True, alpha=0.35)
ax.legend(loc="upper left", frameon=False)
fig.tight_layout()
fig.savefig(Path(__file__).parent / "plots" / "remhos_memory_usage_rocm.png", dpi=150)
plt.close(fig)
