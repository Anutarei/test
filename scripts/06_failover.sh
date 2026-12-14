#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Kill SECONDARY 60003 ==="
mongosh --port 60003 --quiet --eval 'db.getSiblingDB("admin").shutdownServer({force: true})' || true
sleep 10
mongosh --port 60000 --quiet --eval 'rs.status().members.map(m => ({host: m.name, state: m.stateStr, health: m.health}))'

echo "=== 2. Restart 60003 ==="
mongod --shardsvr --replSet shard-a --dbpath ~/mongo-kt5/data/a4 \
  --port 60003 --bind_ip localhost --fork --logpath ~/mongo-kt5/logs/a4.log
sleep 10

echo "=== 3. Kill PRIMARY 60000 (3 of 4 alive -> elections) ==="
mongosh --port 60000 --quiet --eval 'db.getSiblingDB("admin").shutdownServer({force: true})' || true
sleep 15
mongosh --port 60001 --quiet --eval 'rs.status().members.map(m => ({host: m.name, state: m.stateStr, health: m.health}))'

echo "=== 4. Kill 60002 (2 of 4 alive -> quorum lost) ==="
mongosh --port 60002 --quiet --eval 'db.getSiblingDB("admin").shutdownServer({force: true})' || true
sleep 15
mongosh --port 60001 --quiet --eval 'rs.status().members.map(m => ({host: m.name, state: m.stateStr, health: m.health}))'

echo "=== 5. Restart 60000 and 60002 ==="
mongod --shardsvr --replSet shard-a --dbpath ~/mongo-kt5/data/a1 \
  --port 60000 --bind_ip localhost --fork --logpath ~/mongo-kt5/logs/a1.log
mongod --shardsvr --replSet shard-a --dbpath ~/mongo-kt5/data/a3 \
  --port 60002 --bind_ip localhost --fork --logpath ~/mongo-kt5/logs/a3.log
sleep 15
mongosh --port 60001 --quiet --eval 'rs.status().members.map(m => ({host: m.name, state: m.stateStr, health: m.health}))'
