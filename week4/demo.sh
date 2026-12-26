#!/bin/bash
# Week 4 demo: simulation, synthesis, then simulation of the gates.
# Run ./demo.sh while recording the screen. Press Enter to go to the next step.
set -eo pipefail
cd "$(dirname "$0")"
step() { printf '\n=== %s ===\n' "$1"; if [ -t 0 ]; then read -r -p "Press Enter to run... "; fi; }

step "1. Simulate the RTL with the self-checking testbench"
iverilog -Wall -o sim ../week2/design.v ../week3/tb_alu.v
vvp sim

step "2. Synthesize with Yosys (full report: synth_report.txt)"
yosys -q -s synth.ys
sed -n '/=== design hierarchy ===/,/submodules$/p' synth_report.txt
grep "Longest" synth_report.txt

step "3. Simulate the synthesized gates with the same testbench"
iverilog -o sim netlist.v ../week3/tb_alu.v
vvp sim | grep -E "Total|RESULT"

step "4. Prove that the gates match the RTL for every input"
yosys -s equiv.ys | grep "SAT proof finished"

printf '\nDone. Now show schematic_rtl.svg and schematic_full_adder.svg in a browser.\n'
