include .env
export

DB_NAME     ?= r.gershgorin
DB_USER     ?= student
DB_PASSWORD ?= student
DB_HOST     ?= 127.0.0.1
DB_PORT     ?= 5432
DUMP_FILE   ?= $(DB_NAME).sql

PSQL = psql "host=$(DB_HOST) port=$(DB_PORT) dbname=$(DB_NAME) user=$(DB_USER)"
PSQL_FLAGS = -v ON_ERROR_STOP=1 --pset pager=off -q
PGDUMP_FLAGS = --no-owner --no-privileges --clean --if-exists --create --encoding=UTF8

.PHONY: help up down logs db dump check reload schema seed psql clean prune

help:
	@echo "Команды: make db | make dump | make check | make psql | make query Q=..."

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f db

wait:
	@echo "Ожидание готовности PostgreSQL..."
	@for i in $$(seq 1 30); do \
		if docker compose exec -T db pg_isready -U $(DB_USER) -d $(DB_NAME) >/dev/null 2>&1; then \
			echo "✓ PostgreSQL готов"; exit 0; \
		fi; \
		sleep 1; \
	done; \
	echo "✗ Таймаут"; exit 1

db: up wait
	@echo "✓ База $(DB_NAME) готова на $(DB_HOST):$(DB_PORT)"

schema:
	$(PSQL) $(PSQL_FLAGS) -f db/schema.sql

seed:
	$(PSQL) $(PSQL_FLAGS) -f db/seed.sql

reload: down
	docker volume rm fitness-pgdata || true
	@$(MAKE) db

dump:
	docker compose exec -T db pg_dump $(PGDUMP_FLAGS) -U $(DB_USER) $(DB_NAME) > $(DUMP_FILE)
	@echo "✓ Дамп сохранён: $(DUMP_FILE)"

check: dump
	@$(PSQL) $(PSQL_FLAGS) -f $(DUMP_FILE) > /dev/null
	@echo "✓ Дамп загружается без ошибок"

psql:
	$(PSQL)

query:
	@test -n "$(Q)" || (echo "Укажите: make query Q=queries/01_easy.sql"; exit 1)
	$(PSQL) $(PSQL_FLAGS) -f $(Q)

clean:
	docker compose down

prune: clean
	docker volume rm fitness-pgdata || true