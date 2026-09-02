#!/bin/bash
set -e

###
# Инициализируем бд
###

docker compose exec -T mongodb1 mongosh <<EOF
use somedb
db.helloDoc.deleteMany({})
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"ly"+i})
EOF
