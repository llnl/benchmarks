#!/usr/bin/env gnuplot

# Plot Mini-EM weak-scaling FOM per node from CSV.
# Output: elcapitan-weakscaling.png

set datafile separator comma
set encoding utf8
set terminal pngcairo size 1200,720 enhanced font 'DejaVu Sans,12'
set output 'elcapitan-weakscaling.png'

# Okabe-Ito blue for accessible contrast.
set style line 1 lc rgb '#0072B2' lw 2 pt 7 ps 0.9 dt 1
set style line 2 lc rgb '#6b7280' lw 1 dt 2

# Titles / labels
set title 'Mini-EM Weak Scaling on El Capitan' font 'DejaVu Sans,18'
set xlabel 'Node Count'
set ylabel 'FOM/node (G-cell-steps/s/node)' textcolor rgb '#0b0b0b'

set border lc rgb '#374151'
set tics textcolor rgb '#374151'
set grid xtics ytics lc rgb '#d1d5db' lw 1
set key off

# X axis (nodes)
set logscale x 2
set xrange [1:384]
set xtics ('1' 1, '2' 2, '4' 4, '8' 8, '16' 16, '32' 32, '64' 64, '128' 128, '256' 256, '384' 384)
set mxtics 1
set format x '%g'

# Y axis
set format y '%.3f'
set yrange [0.05:0.08]
set ytics 0.005

set lmargin 12
set rmargin 9
set bmargin 5
set tmargin 5

# Baseline (Node 1 FOM/node)
baseline_fom = 0.0771135

# Horizontal baseline arrow and label box
set arrow 1 from graph 0, first baseline_fom to graph 1, first baseline_fom nohead back ls 2
set style textbox opaque fc rgb '#ffffff' noborder margins 0.6,0.25
set label 3 sprintf('Node 1 FOM = %.3f', baseline_fom) at graph 0.58, first baseline_fom center front boxed tc rgb '#374151'

# Efficiency labels at endpoints (based on Parallel Efficiency column)
# Place the endpoint label for the last node near the last data point,
# not on the baseline horizontal line.
last_fom_node = 0.0547057
set label 1 '100.0%' at graph 0, first baseline_fom left offset char 0.3,1.1 tc rgb '#374151'
set label 2 '70.9%' at 384, last_fom_node right offset char -0.3,-1.4 tc rgb '#374151'

# Main line + efficiency annotations near the points.
plot \
  'elcapitan-weakscaling.csv' every ::1 using 1:3 with linespoints ls 1 title 'FOM per node', \
  '' every ::1 using (($1 != 1 && $1 != 384 && int($0) % 2 == 0) ? $1 : 1/0):3:(sprintf('%.1f%%', $4 * 100.0)) with labels center offset char 0,1.1 tc rgb '#374151' notitle, \
  '' every ::1 using (($1 != 1 && $1 != 384 && int($0) % 2 == 1) ? $1 : 1/0):3:(sprintf('%.1f%%', $4 * 100.0)) with labels center offset char 0,-1.4 tc rgb '#374151' notitle
