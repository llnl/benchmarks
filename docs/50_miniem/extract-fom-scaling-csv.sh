#!/bin/sh

# Extract Mini-EM FOM from scale-parametric retry output folders.
# The output FOM column is normalized to G-cell-steps per second per node.
# Usage:
#   ./extract-fom-scaling-csv.sh [output.csv]

set -eu

out=${1:-miniem-scale-fom.csv}
tmp=${out}.tmp.$$
trap 'rm -f "$tmp"' EXIT HUP INT TERM

: > "$tmp"

find . -maxdepth 1 -type d -name 'retry-*' | while IFS= read -r dir; do
    base=${dir#./}

    nodes=$(printf '%s\n' "$base" | sed -n 's/.*-N0*\([0-9][0-9]*\)-.*/\1/p')
    if [ -z "$nodes" ]; then
        printf 'warning: could not determine node count from %s\n' "$base" >&2
        continue
    fi

    elements=$(printf '%s\n' "$base" | sed -n 's/.*-E0*\([0-9][0-9]*\)-.*/\1/p')
    if [ -z "$elements" ]; then
        printf 'warning: could not determine element count from %s\n' "$base" >&2
        continue
    fi

    out_file=$(find "$dir" -maxdepth 1 -type f -name '*.out' | sort | head -n 1)
    if [ -z "$out_file" ]; then
        printf 'warning: no .out file found in %s\n' "$base" >&2
        continue
    fi

    fom_gcells_per_node=$(awk -v nodes="$nodes" '
        /FOM[[:space:]]*\(/ {
            for (i = 1; i <= NF; i++) {
                if ($i == "=") {
                    value = $(i + 1)
                    unit = $(i + 2)
                    prefix = substr(unit, 1, 1)

                    if (prefix == "k") {
                        scale = 1000000.0
                    } else if (prefix == "M") {
                        scale = 1000.0
                    } else if (prefix == "G") {
                        scale = 1.0
                    } else {
                        scale = 1000000000.0
                    }

                    printf "%.6f", value / scale / nodes
                    found = 1
                    exit
                }
            }
        }
        END { if (!found) exit 1 }
    ' "$out_file" 2>/dev/null || true)

    if [ -z "$fom_gcells_per_node" ]; then
        printf 'warning: no FOM performance line found in %s\n' "$out_file" >&2
        continue
    fi

    printf '%s,%s,%s\n' "$elements" "$nodes" "$fom_gcells_per_node" >> "$tmp"
done

{
    printf 'Elements in Each Dimension,Node Count,FOM (G-cell-steps per second per node)\n'
    sort -t, -k1,1n -k2,2n "$tmp"
} > "$out"

printf 'wrote %s\n' "$out"
