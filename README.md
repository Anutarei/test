# test
проверка репозитория по студенческому вопросу

# КТ5. Шардированный кластер MongoDB

## Архитектура
- Сегмент A (`shard-a`): `localhost:60000–60003` (набор реплик из 4 узлов)
- Сегмент B (`shard-b`): `localhost:50000–50003` (4 узла)
- Сегмент C (`shard-c`): `localhost:40000–40003` (4 узла)
- Конфигурационные серверы (`configrs`): `localhost:30000–30002`
- Маршрутизатор `mongos`: `localhost:20000`

## Запуск
```bash
scripts/01_start_all.sh
scripts/02_init_replicasets.sh
scripts/03_start_mongos.sh
scripts/04_add_shards.sh
## Пункт 2. Запись и чтение

mongosh --port 20000 --file scripts/05_write_read.js

Результаты пункта 2:
- Создана БД kt5, коллекция items, шардированная по {_id: "hashed"}.
- Вставлено 20 000 документов, распределены по shard-a, shard-b, shard-c.
- Запрос по key -> SINGLE_SHARD, по amount -> SHARD_MERGE.

Пункт 3. Падение узлов, голосование, переконфигурирование:
- Падение одного SECONDARY (60003): сегмент жив, запись идёт.
- Падение PRIMARY (60000) при 3 из 4 живых: выборы нового PRIMARY, запись продолжается.
- Падение ещё одного узла (60002): 2 из 4, кворум (3) потерян, запись невозможна.
- Возврат узлов: кластер восстановлен (1 PRIMARY + 3 SECONDARY).
Сценарий: scripts/06_failover.sh.

Остановка кластера:
mongosh --port 20000 --quiet --eval 'db.getSiblingDB("admin").shutdownServer()'
for p in 60000 60001 60002 60003 50000 50001 50002 50003 40000 40001 40002 40003 30000 30001 30002; do
  mongosh --port $p --quiet --eval 'db.getSiblingDB("admin").shutdownServer({force: true})' || true
done