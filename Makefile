lint:
	docker compose run --rm devbox lua-language-server --check /app --checklevel=Warning

format:
	docker compose run --rm devbox stylua /app

test:
	docker compose run --rm devbox busted /app