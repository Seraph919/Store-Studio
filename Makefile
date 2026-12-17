MCP ?= false

COMPOSE := docker compose

ifeq ($(MCP),true)
COMPOSE += --profile mcp
endif

up:
	$(COMPOSE) up -d --build

build:
	mvn clean package -DskipTests

down:
	docker compose --profile "*" down

logs:
	docker compose --profile "*" logs -f

db:
	docker compose exec -it postgres psql -U postgres -d store_db

clean:
	docker compose --profile "*" down -v

re: clean up

backup:
	docker compose exec backup ls -lh /backups

restore:
	@./scripts/restore.sh $(if $(FILE),$(FILE),--list)

ps:
	@docker compose --profile "*" ps -a --format "table {{.Name}}\t{{.State}}\t{{.Health}}\t{{.RunningFor}}\t{{.Ports}}"

mcp-up:
	docker compose up -d --build mcp

mcp-down:
	docker compose stop mcp
	docker compose rm -f mcp

mcp-logs:
	docker compose logs -f mcp

.PHONY: build up down logs db clean re ps backup restore mcp-up mcp-down mcp-logs
