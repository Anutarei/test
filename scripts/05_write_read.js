// Подключаемся через mongos (порт 20000)
const db = db.getSiblingDB("kt5");

// Включаем шардирование БД (необязательно с 6.0, но наглядно)
sh.enableSharding("kt5");

// Шардируем коллекцию по хешированному _id
sh.shardCollection("kt5.items", { _id: "hashed" });

// Вставляем 20 000 документов пакетами
for (let b = 0; b < 20; b++) {
  db.items.insertMany(
    Array.from({ length: 1000 }, (_, i) => ({
      key: "k" + b + "_" + i,
      amount: Math.random() * 1000,
      createdAt: new Date()
    }))
  );
}

print("Count: " + db.items.countDocuments());
print("Estimated: " + db.items.estimatedDocumentCount());

// Распределение по шардам
printjson(db.items.getShardDistribution());

// Чтение: целевой запрос по ключу
printjson(db.items.findOne({ key: "k7_123" }));

// План запроса по ключу (SINGLE_SHARD) и широковещательный (SHARD_MERGE)
print("Stage by key:  " + db.items.find({ key: "k7_123" }).explain().queryPlanner.winningPlan.stage);
print("Stage by amount: " + db.items.find({ amount: { $gt: 500 } }).explain().queryPlanner.winningPlan.stage);
