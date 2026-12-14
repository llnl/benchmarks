#!/usr/bin/env gnuplot

# Plot SPARTA single-node Hops memory usage from CSV.
# Output: hops-memory-performance.png

set datafile separator comma
set encoding utf8
set terminal pngcairo size 1200,720 enhanced font 'DejaVu Sans,12'
set output 'hops-memory-performance.png'

# Okabe-Ito green for accessible contrast.
set style line 1 lc rgb '#009E73' lw 2 pt 7 ps 0.9 dt 1

set title 'SPARTA: Hops Single-Rank/GPU Memory Usage' font 'DejaVu Sans,18'
set xlabel 'Local Grid Size (nloc)'
set ylabel 'CUDA Memory per MPI rank/GPU (GiB)' textcolor rgb '#0b0b0b'

set border lc rgb '#374151'
set tics textcolor rgb '#374151'
set grid xtics ytics lc rgb '#d1d5db' lw 1
set key off

set xrange [150:310]
set xtics 20
set mxtics 2
set format x '%g'

set yrange [0:80]
set ytics 10
set format y '%.0f'

set lmargin 12
set rmargin 5
set bmargin 5
set tmargin 5

plot 'hops-memory-performance.csv' every ::1 using 1:3 with linespoints ls 1 title 'CUDA Memory per MPI rank/GPU (GiB)'
