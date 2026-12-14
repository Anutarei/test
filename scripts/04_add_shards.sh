#!/usr/bin/env bash
set -euo pipefail

mongosh --port 20000 --quiet --eval '
sh.addShard("shard-a/localhost:60000,localhost:60001,localhost:60002,localhost:60003");
sh.addShard("shard-b/localhost:50000,localhost:50001,localhost:50002,localhost:50003");
sh.addShard("shard-c/localhost:40000,localhost:40001,localhost:40002,localhost:40003");
'
echo "Shards added."
