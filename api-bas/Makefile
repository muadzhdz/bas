.DEFAULT_GOAL := help

.PHONY: help up down restart rebuild logs ps sh mysql test vet fmt smoke clean

help: ## Tampilkan daftar perintah
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

up: ## Build ulang image + nyalakan db & app
	docker compose up -d --build

down: ## Matikan container (data DB tetap aman di volume)
	docker compose down

restart: ## Restart app tanpa build ulang
	docker compose restart app

rebuild: ## Build app dari nol tanpa cache
	docker compose build --no-cache app
	docker compose up -d

logs: ## Lihat log app realtime (Ctrl+C untuk keluar)
	docker compose logs -f app

ps: ## Status container
	docker compose ps

sh: ## Masuk ke shell dalam container app
	docker compose exec app sh

mysql: ## Masuk ke MySQL di container db
	docker compose exec db sh -c 'mysql -u "$$MYSQL_USER" -p"$$MYSQL_PASSWORD" "$$MYSQL_DATABASE"'

test: ## Jalankan unit test Go
	go test -v ./...

vet: ## Jalankan go vet
	go vet ./...

fmt: ## Format semua file Go
	gofmt -w .

smoke: ## Jalankan live CRUD smoke test untuk seluruh 17 tabel + Swagger
	python3 scripts/smoke_test.py http://localhost:$${APP_PORT:-8085}

clean: ## Hapus container + volume (DATA DB HILANG)
	docker compose down -v
