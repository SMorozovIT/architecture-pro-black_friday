# mongo-sharding-repl

## Запуск

Запустите контейнеры:

```shell
docker compose up -d
```

Инициализируйте репликацию, шардирование и заполните коллекцию тестовыми данными:

```shell
./scripts/mongo-init.sh
```

Скрипт сам инициализирует config server, replica set для обоих шардов, добавляет шарды в кластер, включает шардирование для `somedb.helloDoc` и вставляет 1000 тестовых документов.

## Проверка

Откройте приложение:

```text
http://localhost:8080
```

В ответе должны быть:

- `mongo_topology_type: Sharded`
- `collections.helloDoc.documents_count` со значением `1000`
- `shards` с двумя шардами: `shard1` и `shard2`

Проверить распределение документов можно и через MongoDB:

```shell
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
db.helloDoc.getShardDistribution()
EOF
```

Проверить состояние реплик можно так:

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.status().members.map(member => ({ name: member.name, state: member.stateStr }))
EOF

docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<EOF
rs.status().members.map(member => ({ name: member.name, state: member.stateStr }))
EOF
```
