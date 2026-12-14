#!/usr/bin/env bash
set -euo pipefail

init_rs () {
  local port=$1; local name=$2; local p0=$3; local p1=$4; local p2=$5; local p3=$6
  mongosh --port "$port" --quiet --eval "
    rs.initiate({
      _id: '$name',
      members: [
        {_id: 0, host: 'localhost:$p0'},
        {_id: 1, host: 'localhost:$p1'},
        {_id: 2, host: 'localhost:$p2'},
        {_id: 3, host: 'localhost:$p3'}
      ]
    })"
}

# Сегмент A (60000-60003)
init_rs 60000 shard-a 60000 60001 60002 60003
# Сегмент B (50000-50003)
init_rs 50000 shard-b 50000 50001 50002 50003
# Сегмент C (40000-40003)
init_rs 40000 shard-c 40000 40001 40002 40003

echo "Replica sets initialized."
