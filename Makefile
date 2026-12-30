help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s$(CLR_RESET) %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

## —— Docker ——————————————————————————————————————————————————————————————
build: ## Rebuild all docker images and start containers
	docker compose up --build -d

start: ## Launch the containers
	docker compose up -d

tui: ## Launch ui in container
	docker compose run --rm tui

down: ## Stop Containers
	docker compose down

remove_volume: ## Delete all containers and volumes
	docker compose down -v

logs: ## Log containers
	docker compose logs -f

## —— Tui ——————————————————————————————————————————————————————————————
local_tui_install: ## Compile TUI locally
	uv venv .tuienv
	. .tuienv/bin/activate; uv pip install -r tui/requirements.txt

local_tui: ## Start TUI locally
	. .tuienv/bin/activate; uv run tui/src/main.py