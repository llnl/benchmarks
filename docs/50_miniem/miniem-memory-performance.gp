#!/usr/bin/env gnuplot

# Plot Mini-EM single-node memory usage from CSV.
# Output: miniem-memory-performance.png

set datafile separator comma
set encoding utf8
set terminal pngcairo size 1200,720 enhanced font 'DejaVu Sans,12'
set output 'miniem-memory-performance.png'

# Okabe-Ito green for accessible contrast.
set style line 1 lc rgb '#009E73' lw 2 pt 7 ps 0.9 dt 1

set title 'Mini-EM: El Capitan Single-Rank/GPU Memory Usage' font 'DejaVu Sans,18'
set xlabel 'Elements in Each Dimension'
set ylabel 'HIP Memory per MPI rank/GPU (GiB)' textcolor rgb '#0b0b0b'

set border lc rgb '#374151'
set tics textcolor rgb '#374151'
set grid xtics ytics lc rgb '#d1d5db' lw 1
set key off

set xrange [60:132]
set xtics 10
set mxtics 2
set format x '%g'

set yrange [0:80]
set ytics 10
set format y '%.0f'

set lmargin 12
set rmargin 5
set bmargin 5
set tmargin 5

plot 'miniem-memory-performance.csv' every ::1 using 1:2 with linespoints ls 1 title 'HIP Memory per MPI rank/GPU (GiB)'
