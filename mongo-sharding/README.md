# mongo-sharding

## Запуск

Запустите контейнеры:

```shell
docker compose up -d
```

Инициализируйте шардирование и заполните коллекцию тестовыми данными:

```shell
./scripts/mongo-init.sh
```

Скрипт сам инициализирует config server, оба шарда, добавляет шарды в кластер, включает шардирование для `somedb.helloDoc` и вставляет 1000 тестовых документов.

## Проверка

Откройте приложение:

```text
http://localhost:8080
```

В ответе должны быть:

- `mongo_topology_type: Sharded`
- `collections.helloDoc.documents_count` со значением `1000`
- `shards` с двумя шардами: `shard1` и `shard2`

Количество документов можно проверить и через MongoDB:

```shell
docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
db.helloDoc.getShardDistribution()
EOF
```
