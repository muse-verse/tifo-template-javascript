# SPDX-License-Identifier: MIT-0
.DEFAULT_GOAL := help
IMAGE ?= tifo-javascript:local
.PHONY: help setup run build fmt fmt-check lint test test-concurrency coverage security check docker-build docker-test clean
help: ## List developer commands.
	@awk 'BEGIN {FS=":.*## "}; /^[a-z-]+:.*## / {printf "%-18s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
setup: ## Install exact dependencies from the lockfile.
	npm ci
run: ## Start the service.
	npm start
build: ## Verify JavaScript module syntax without emitting artifacts.
	npm run build
fmt: ## Apply formatting.
	npm run format
fmt-check: ## Check formatting without writing files.
	npm run format:check
lint: ## Run ESLint with zero warnings allowed.
	npm run lint
test: ## Run the Node.js test suite.
	npm test
test-concurrency: ## Test concurrent requests and graceful shutdown.
	node --test --test-name-pattern='concurrent|in-flight|shutdown' test/*.test.mjs
coverage: ## Report coverage of src/ modules.
	mkdir -p coverage
	bash -o pipefail -c 'npm run coverage | tee coverage/report.txt'
security: ## Audit the lockfile, source, workflows, and built image.
	npm audit --audit-level=high
	./scripts/security repo
	$(MAKE) docker-build
	./scripts/security image "$(IMAGE)"
check: fmt-check lint build coverage ## Run formatting, lint, syntax check, tests, and coverage.
docker-build: ## Build the non-root runtime image.
	docker build --tag "$(IMAGE)" .
docker-test: ## Smoke-test the non-root, read-only container.
	./scripts/container-test "$(IMAGE)"
clean: ## Remove only the coverage report.
	node --input-type=module -e 'import { rmSync } from "node:fs"; rmSync("coverage", { recursive: true, force: true });'
