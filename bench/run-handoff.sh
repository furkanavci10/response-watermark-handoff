#!/bin/sh
set -eu
mkdir -p build
iverilog -g2005 -s handoff_probe -o build/handoff bench/handoff_probe.v
vvp build/handoff "+handoff_case=${1:-1}"
