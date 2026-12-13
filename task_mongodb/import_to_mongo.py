import sqlite3
from pymongo import MongoClient
from collections import defaultdict
conn = sqlite3.connect("nanoedu.db")
conn.row_factory = sqlite3.Row
cur = conn.cursor()
query = """
SELECT 
    f.id   AS fo_id,     f.name AS fo_name,
    r.id   AS region_id, r.name AS region_name,
    c.id   AS city_id,   c.name AS city_name
FROM sp_fo f
JOIN sp_region r ON r.sp_fo_id = f.id
JOIN sp_city   c ON c.sp_region_id = r.id
"""
cur.execute(query)
rows = cur.fetchall()

hierarchy = defaultdict(lambda: {
    "name": None,
    "regions": defaultdict(lambda: {"name": None, "cities": []})
})

for row in rows:
    fo_id = row["fo_id"]
    hierarchy[fo_id]["name"] = row["fo_name"]
    reg_id = row["region_id"]
    hierarchy[fo_id]["regions"][reg_id]["name"] = row["region_name"]
    hierarchy[fo_id]["regions"][reg_id]["cities"].append(row["city_name"])

mongo_docs = []
for fo_id, data in hierarchy.items():
    doc = {
        "_id": fo_id,
        "fo_name": data["name"],
        "regions": [
            {
                "region_id": reg_id,
                "region_name": reg_data["name"],
                "cities": reg_data["cities"],
            }
            for reg_id, reg_data in data["regions"].items()
        ],
    }
    mongo_docs.append(doc)

client = MongoClient("mongodb://localhost:27017/")
collection = client["nanoedu"]["mytable"]
collection.delete_many({})

if mongo_docs:
    collection.insert_many(mongo_docs)
    print(f"Импортировано {len(mongo_docs)} документов (федеральных округов).")
else:
    print("Данные не найдены — проверьте имена полей в запросе.")

cur.close()
conn.close()
client.close()