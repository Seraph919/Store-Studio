
COMMAND = docker compose

up:
	$(COMMAND) up -d --build

build:
	mvn clean package -DskipTests

down:
	$(COMMAND) down

logs:
	$(COMMAND) logs -f

db:
	$(COMMAND) exec -it postgres psql -U postgres -d store_db

clean:
	$(COMMAND) down -v

re: clean up

backup:
	$(COMMAND) exec backup ls -lh /backups

ps:
	@$(COMMAND) ps -a --format "table {{.Name}}\t{{.State}}\t{{.Health}}\t{{.RunningFor}}\t{{.Ports}}"

.PHONY: build up down logs db clean ps backup