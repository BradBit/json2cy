.PHONY: generate test all clean help

# Default target
all: generate test

# Generate Cypress tests from tests.json
generate:
	@echo "Generating tests from tests.json..."
	@docker-compose run --rm generate

# Run Cypress tests
test:
	@echo "Running Cypress tests..."
	@docker-compose run --rm cypress

# Generate and run tests in one command
run: generate test

# Clean generated test files
clean:
	@echo "Cleaning generated tests..."
	@rm -f cypress/e2e/generated/*.cy.js
	@echo "Done."

# Stop and remove containers
down:
	@docker-compose down

# Show help
help:
	@echo "Available commands:"
	@echo "  make generate  - Generate Cypress tests from tests.json"
	@echo "  make test      - Run Cypress tests"
	@echo "  make run       - Generate and run tests (same as 'make all')"
	@echo "  make clean     - Remove generated test files"
	@echo "  make down      - Stop Docker containers"
	@echo "  make help      - Show this help"
