#!/usr/bin/env bash
set -euo pipefail

DATA=~/mongo-kt5/data
LOGS=~/mongo-kt5/logs
mkdir -p "$DATA" "$LOGS"

# Сегмент A (60000-60003)
for i in 0 1 2 3; do
  port=$((60000 + i)); dir="$DATA/a$((i+1))"; mkdir -p "$dir"
  mongod --shardsvr --replSet shard-a --dbpath "$dir" --port "$port" \
    --bind_ip localhost --fork --logpath "$LOGS/a$((i+1)).log"
done

# Сегмент B (50000-50003)
for i in 0 1 2 3; do
  port=$((50000 + i)); dir="$DATA/b$((i+1))"; mkdir -p "$dir"
  mongod --shardsvr --replSet shard-b --dbpath "$dir" --port "$port" \
    --bind_ip localhost --fork --logpath "$LOGS/b$((i+1)).log"
done

# Сегмент C (40000-40003)
for i in 0 1 2 3; do
  port=$((40000 + i)); dir="$DATA/c$((i+1))"; mkdir -p "$dir"
  mongod --shardsvr --replSet shard-c --dbpath "$dir" --port "$port" \
    --bind_ip localhost --fork --logpath "$LOGS/c$((i+1)).log"
done

# Конфиг-серверы (30000-30002)
for i in 0 1 2; do
  port=$((30000 + i)); dir="$DATA/cfg$((i+1))"; mkdir -p "$dir"
  mongod --configsvr --replSet configrs --dbpath "$dir" --port "$port" \
    --bind_ip localhost --fork --logpath "$LOGS/cfg$((i+1)).log"
done

echo "Started all mongod processes (15 total)."
