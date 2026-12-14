#!/usr/bin/env bash
set -euo pipefail

# Инициализация configrs (идемпотентно: если уже инициализирован — пропустит)
mongosh --port 30000 --quiet --eval '
try {
  rs.status();
} catch (e) {
  rs.initiate({
    _id: "configrs",
    configsvr: true,
    members: [
      {_id: 0, host: "localhost:30000"},
      {_id: 1, host: "localhost:30001"},
      {_id: 2, host: "localhost:30002"}
    ]
  });
}'

sleep 10

# Запуск mongos
mongos --configdb configrs/localhost:30000,localhost:30001,localhost:30002 \
  --port 20000 --bind_ip localhost --fork --logpath ~/mongo-kt5/logs/mongos.log

echo "mongos started on 20000."
