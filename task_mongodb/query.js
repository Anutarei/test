db.mytable.aggregate([
  { $match: { fo_name: /Центральный/i } },
  { $unwind: "$regions" },
  { $unwind: "$regions.cities" },
  { $project: { _id: 0, region: "$regions.region_name", city: "$regions.cities" } },
  { $sort: { region: 1, city: 1 } }
])
