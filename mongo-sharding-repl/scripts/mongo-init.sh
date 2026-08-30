#!/bin/bash
set -e

###
# Инициализируем репликацию, шардирование и заполняем коллекцию тестовыми данными
###

docker compose exec -T configSrv mongosh --port 27017 --quiet <<'EOF'
try {
  rs.status()
} catch (error) {
  rs.initiate({
    _id: "config_server",
    configsvr: true,
    members: [
      { _id: 0, host: "configSrv:27017" }
    ]
  })
}
EOF

docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<'EOF'
try {
  rs.status()
} catch (error) {
  rs.initiate({
    _id: "shard1",
    members: [
      { _id: 0, host: "shard1-1:27018" },
      { _id: 1, host: "shard1-2:27018" },
      { _id: 2, host: "shard1-3:27018" }
    ]
  })
}
EOF

docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<'EOF'
try {
  rs.status()
} catch (error) {
  rs.initiate({
    _id: "shard2",
    members: [
      { _id: 0, host: "shard2-1:27019" },
      { _id: 1, host: "shard2-2:27019" },
      { _id: 2, host: "shard2-3:27019" }
    ]
  })
}
EOF

for node in "configSrv 27017" "shard1-1 27018" "shard2-1 27019"; do
  set -- $node
  docker compose exec -T "$1" mongosh --port "$2" --quiet <<'EOF'
const deadline = Date.now() + 60000
while (Date.now() < deadline) {
  try {
    if (rs.status().members.some((member) => member.stateStr === "PRIMARY")) {
      quit(0)
    }
  } catch (error) {}
  sleep(1000)
}
quit(1)
EOF
done

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
if (!db.adminCommand({ listShards: 1 }).shards.some((shard) => shard._id === "shard1")) {
  sh.addShard("shard1/shard1-1:27018,shard1-2:27018,shard1-3:27018")
}
if (!db.adminCommand({ listShards: 1 }).shards.some((shard) => shard._id === "shard2")) {
  sh.addShard("shard2/shard2-1:27019,shard2-2:27019,shard2-3:27019")
}
sh.enableSharding("somedb")
use somedb
db.helloDoc.deleteMany({})
db.helloDoc.createIndex({ age: "hashed" })
try {
  sh.shardCollection("somedb.helloDoc", { age: "hashed" })
} catch (error) {
  if (!error.message.includes("already sharded")) {
    throw error
  }
}
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})
EOF
