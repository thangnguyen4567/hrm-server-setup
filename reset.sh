docker restart identity
docker restart evaapi
docker restart sharedapi
docker restart sysapi
docker restart hreapi

cd docker && docker compose up -d --force-recreate --build nginx
docker compose up -d --force-recreate --build evaapi


docker compose down
docker volume rm grafana_data
docker compose up -d