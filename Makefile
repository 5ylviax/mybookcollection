# Read .env (if present). Values are only passed to targets that export them.
-include .env

.DEFAULT_GOAL := all
.PHONY: all fmt vet lint test tidy run db-up db-down db-logs

all: fmt vet lint test

fmt:
	go fmt ./...

vet:
	go vet ./...

lint:
	staticcheck ./...

test:
	go test ./...

tidy:
	go mod tidy

run: export DATABASE_URL := $(DATABASE_URL)
run:
	go run ./cmd

db-up:
	docker compose up -d db

db-down:
	docker compose down

db-logs:
	docker compose logs -f db
