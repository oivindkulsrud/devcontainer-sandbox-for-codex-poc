.PHONY: install start dev codex env-check clean help devcontainer-build devcontainer-up devcontainer-refresh devcontainer-shell devcontainer-open devcontainer-down devcontainer-delete

# App name
APP_NAME=hello-webapp
PORT=8980
DEVCONTAINER_IMAGE=nodejs-devcontainer-test-dev

# Install dependencies
install:
	@echo "Installing dependencies..."
	npm install
	@echo "Install complete!"

# Start the application
start: install
	@echo "Starting $(APP_NAME) on port $(PORT)..."
	npm start

# Start with auto-reload
dev: install
	@echo "Starting $(APP_NAME) in development mode on port $(PORT)..."
	npm run dev

# Run codex with full auto-approval bypassing sandbox
codex:
	@echo "Starting OpenAI Codex with full auto-approval..."
	@if [ -z "$$OPENAI_API_KEY" ]; then \
		echo "Error: OPENAI_API_KEY not set"; \
		echo "Set it with: export OPENAI_API_KEY=your-key-here"; \
		exit 1; \
	fi
	@echo "Using OPENAI_API_KEY from environment"
	@echo "⚠️  DANGER MODE: Auto-approves ALL actions and bypasses sandbox"
	OPENAI_API_KEY=$$OPENAI_API_KEY OPENAI_KEY=$$OPENAI_API_KEY codex --dangerously-bypass-approvals-and-sandbox

# Check environment and installed tools
env-check:
	@echo "Environment Check:"
	@echo "=================="
	@echo "Node.js version: $$(node --version)"
	@echo "npm version: $$(npm --version)"
	@echo "OPENAI_API_KEY: $$(if [ -n "$$OPENAI_API_KEY" ]; then echo "Set"; else echo "Not set"; fi)"
	@echo ""
	@echo "Available AI tools:"
	@command -v codex >/dev/null 2>&1 && echo "  ✓ @openai/codex" || echo "  ✗ @openai/codex (install: npm install -g @openai/codex)"
	@command -v gh >/dev/null 2>&1 && gh copilot --version >/dev/null 2>&1 && echo "  ✓ GitHub Copilot CLI" || echo "  ✗ GitHub Copilot CLI"

# Clean dependencies and caches
clean:
	@echo "Cleaning..."
	rm -rf node_modules package-lock.json
	npm cache clean --force
	@echo "Clean complete!"

# Build devcontainer image
devcontainer-build:
	@echo "Building devcontainer image..."
	@if command -v devcontainer >/dev/null 2>&1; then \
		devcontainer build --workspace-folder . --image-name $(DEVCONTAINER_IMAGE); \
	else \
		echo "Building with Docker..."; \
		docker build -t $(DEVCONTAINER_IMAGE) .devcontainer/; \
	fi
	@echo "Devcontainer image built!"

# Start devcontainer
devcontainer-up: devcontainer-build
	@echo "Starting devcontainer..."
	@if [ -z "$$OPENAI_API_KEY" ]; then \
		echo "Warning: OPENAI_API_KEY not set in your environment"; \
		echo "Set it with: export OPENAI_API_KEY=your-key-here"; \
	fi
	@if command -v devcontainer >/dev/null 2>&1; then \
		OPENAI_API_KEY=$$OPENAI_API_KEY devcontainer up --workspace-folder . && \
		CONTAINER=$$(docker ps --format '{{.ID}}\t{{.Image}}' | grep "vsc-golang-devcontainer-test\|vsc-nodejs-devcontainer-test" | cut -f1 | head -n 1) && \
		if [ -n "$$CONTAINER" ]; then \
			echo "Setting up OPENAI_API_KEY in container..."; \
			docker exec -u vscode $$CONTAINER bash -c "echo 'export OPENAI_API_KEY=\"$$OPENAI_API_KEY\"' >> ~/.bashrc"; \
			docker exec -u vscode $$CONTAINER bash -c "echo 'export OPENAI_KEY=\"$$OPENAI_API_KEY\"' >> ~/.bashrc"; \
			docker exec -u vscode $$CONTAINER bash -c "mkdir -p ~/.config/codex && echo '{\"apiKey\":\"$$OPENAI_API_KEY\"}' > ~/.config/codex/config.json"; \
			echo "OPENAI_API_KEY configured!"; \
		fi; \
	else \
		echo "Starting with Docker..."; \
		docker run -d --name $(APP_NAME)-dev \
			-v $(PWD):/workspace \
			-w /workspace \
			-p $(PORT):$(PORT) \
			-e OPENAI_API_KEY=$(OPENAI_API_KEY) \
			$(DEVCONTAINER_IMAGE) sleep infinity; \
		echo "Container started. Connect with: docker exec -it $(APP_NAME)-dev bash"; \
	fi

# Rebuild devcontainer from scratch (no cache)
devcontainer-refresh: devcontainer-down
	@echo "Removing old devcontainer image..."
	@docker rmi $(DEVCONTAINER_IMAGE) 2>/dev/null || true
	@docker images | grep "vsc-golang-devcontainer-test" | awk '{print $$3}' | xargs -r docker rmi -f 2>/dev/null || true
	@echo "Rebuilding devcontainer from scratch..."
	@$(MAKE) devcontainer-up

# Connect to devcontainer shell
devcontainer-shell:
	@echo "Connecting to devcontainer shell..."
	@CONTAINER=$$(docker ps --format '{{.ID}}\t{{.Image}}' | grep "vsc-golang-devcontainer-test\|vsc-nodejs-devcontainer-test" | cut -f1 | head -n 1); \
	if [ -z "$$CONTAINER" ]; then \
		CONTAINER=$$(docker ps --format '{{.Names}}' | grep "$(APP_NAME)-dev" | head -n 1); \
	fi; \
	if [ -z "$$CONTAINER" ]; then \
		CONTAINER=$$(docker ps --filter "ancestor=$(DEVCONTAINER_IMAGE)" --format "{{.ID}}" | head -n 1); \
	fi; \
	if [ -z "$$CONTAINER" ]; then \
		echo "Error: No running devcontainer found."; \
		echo "Start it first with: make devcontainer-up"; \
		exit 1; \
	else \
		echo "Connecting to container: $$CONTAINER"; \
		docker exec -it -u vscode -w /workspaces/golang-devcontainer-test $$CONTAINER bash; \
	fi

# Open in VSCode devcontainer
devcontainer-open:
	@echo "Opening in VSCode devcontainer..."
	@if command -v code >/dev/null 2>&1; then \
		code --folder-uri vscode-remote://dev-container+$(shell pwd | sed 's/\//\%2F/g')/workspace; \
	else \
		echo "VSCode CLI not found. Please open VSCode and use 'Dev Containers: Reopen in Container'"; \
	fi

# Stop and remove devcontainer
devcontainer-down:
	@echo "Stopping devcontainer..."
	@docker stop $(APP_NAME)-dev 2>/dev/null || true
	@docker rm $(APP_NAME)-dev 2>/dev/null || true
	@echo "Devcontainer stopped!"

# Completely delete devcontainer (containers and images)
devcontainer-delete:
	@echo "Deleting all devcontainer resources..."
	@echo "Stopping containers..."
	@docker ps -a --format "{{.ID}}\t{{.Image}}" | grep -E "vsc-golang-devcontainer\|vsc-nodejs-devcontainer\|nodejs-devcontainer-test\|$(APP_NAME)-dev" | cut -f1 | xargs -r docker rm -f 2>/dev/null || true
	@echo "Removing images..."
	@docker images --format "{{.ID}}\t{{.Repository}}" | grep -E "vsc-golang-devcontainer\|vsc-nodejs-devcontainer\|nodejs-devcontainer-test" | cut -f1 | xargs -r docker rmi -f 2>/dev/null || true
	@docker rmi $(DEVCONTAINER_IMAGE) 2>/dev/null || true
	@echo "Devcontainer completely deleted!"

# Show help
help:
	@echo "Available targets:"
	@echo ""
	@echo "Application:"
	@echo "  install             - Install npm dependencies"
	@echo "  start               - Start the application on port $(PORT)"
	@echo "  dev                 - Start with auto-reload (nodemon)"
	@echo "  codex               - Run OpenAI Codex with full auto-approval (danger mode)"
	@echo "  env-check           - Check environment and installed tools"
	@echo "  clean               - Remove dependencies and caches"
	@echo ""
	@echo "DevContainer:"
	@echo "  devcontainer-build   - Build the devcontainer image"
	@echo "  devcontainer-up      - Build and start the devcontainer"
	@echo "  devcontainer-refresh - Rebuild devcontainer from scratch (no cache)"
	@echo "  devcontainer-shell   - Connect to running devcontainer via CLI"
	@echo "  devcontainer-open    - Open project in VSCode devcontainer"
	@echo "  devcontainer-down    - Stop and remove the devcontainer"
	@echo "  devcontainer-delete  - Completely delete devcontainer (containers + images)"
	@echo ""
	@echo "Other:"
	@echo "  help                - Show this help message"
