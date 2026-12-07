
up:
	docker compose up -d --build

build:
	mvn clean package -DskipTests

down:
	docker compose down

logs:
	docker compose logs -f

db:
	docker compose exec -it postgres psql -U postgres -d store_db

clean:
	docker compose down -v

re: clean up

backup:
	docker compose exec backup ls -lh /backups

restore:
	@./scripts/restore.sh $(if $(FILE),$(FILE),--list)

ps:
	@docker compose ps -a --format "table {{.Name}}\t{{.State}}\t{{.Health}}\t{{.RunningFor}}\t{{.Ports}}"

.PHONY: build up down logs db clean ps backup restore