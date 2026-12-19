#  Курсовая по БД — Информационная система фитнес-клуба

**Предметная область:** учёт клиентов, абонементов, тренеров, групповых занятий и записей на них.
**СУБД:** PostgreSQL 17 · кодировка UTF-8 · 5 таблиц · 10 запросов (4+3+3).

## Быстрый старт

```bash
make db       # Поднять базу
make psql     # Зайти в psql
make dump     # Создать дамп
make check    # Проверить дамп
```

## Структура

```
db/          — schema.sql и seed.sql
queries/     — 10 запросов (01_easy.sql ... 10_hard.sql)
docs/        — ER-диаграмма (er.mmd) и отчёт (report.md)
r.gershgorin.sql — итоговый дамп
```

## Требования

- Docker Desktop
- Git + Git Bash
- PostgreSQL Client (`psql`, `pg_dump`)