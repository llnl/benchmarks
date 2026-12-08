#!/usr/bin/gnuplot
set terminal pngcairo enhanced size 1024, 768 dashed font 'Helvetica,18'
set output "elcapitan-weakscaling.png"

set title "MiniEM Weak Scaling on El Capitan" font "serif,22"
set xlabel "Nodes"
set ylabel "Figure of Merit (FOM)"

set logscale x 2
set xrange [0.8:420]

set xtics ("1" 1, "2" 2, "4" 4, "8" 8, "16" 16, "32" 32, "64" 64, "128" 128, "256" 256, "384" 384)

set y2label "Parallel Efficiency"
set y2tics

set grid
set datafile separator comma
set key left top

set style line 1 linetype 6 dashtype 1 linecolor rgb "#FF0000" linewidth 2 pointtype 6 pointsize 3
set style line 2 linetype 1 dashtype 2 linecolor rgb "#0000FF" linewidth 2 pointtype 7 pointsize 3

plot \
  'elcapitan-weakscaling.csv' using 1:2 with linespoints linestyle 1 title 'FOM', \
  '' using 1:3 axes x1y2 with linespoints linestyle 2 title 'Parallel Efficiency'
