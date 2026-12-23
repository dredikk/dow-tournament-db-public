# GNU Make + PostgreSQL client tools. Example: make db PORT=5432
HOST ?= 127.0.0.1
PORT ?= 5432
ROLE ?= postgres
DB ?= dredikk
OUT ?= dredikk-new.sql
CONN = -h $(HOST) -p $(PORT) -U $(ROLE)
SQL = psql -X $(CONN) -v ON_ERROR_STOP=1 -P pager=off -d "$(DB)"
export PGCLIENTENCODING = UTF8

.PHONY: db check dump plans
db:
	createdb $(CONN) -T template0 -E UTF8 --locale=C "$(DB)"
	$(SQL) -1 -f db/schema.sql -f db/seed.sql -f db/indexes.sql -c ANALYZE

check:
	$(SQL) $(foreach file,$(sort $(wildcard queries/*.sql)),-f $(file)) -f db/check.sql

dump:
	pg_dump $(CONN) --no-owner --no-privileges --clean --if-exists --create -E UTF8 -d "$(DB)" -f "$(OUT)"

plans:
	$(SQL) -f db/plans.sql
