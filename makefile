SHELL := /bin/bash
.DEFAULT_GOAL := deps

.PHONY: deps
deps:
	@echo "→ Downloading Go modules..."
	@go mod download
	@echo "✓ Go modules ready"

.PHONY: tools
tools:
	@echo "→ Installing dev tools..."
	@go install golang.org/x/tools/cmd/goimports@latest
	@go install honnef.co/go/tools/cmd/staticcheck@latest
	@go install golang.org/x/vuln/cmd/govulncheck@latest
	@curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/master/install.sh \
		| sh -s -- -b $${GOBIN:-$$(go env GOPATH)/bin}
	@echo "✓ Dev tools ready"

.PHONY: setup
setup: deps tools
	@echo "✓ Environment ready"

.PHONY: install
install:
	@echo "→ Installing gollama..."
	@go install -trimpath -ldflags="-s -w" .
	@echo "✓ Installed to $$(go env GOPATH)/bin/gollama"

.PHONY: clean
clean:
	@echo "→ Cleaning..."
	@go clean -cache -testcache
	@echo "✓ Cleaned"

.PHONY: tidy
tidy:
	@echo "→ Tidying dependencies..."
	@go mod tidy
	@go mod verify
	@echo "✓ Dependencies tidied and verified"

.PHONY: update
update:
	@echo "→ Updating dependencies..."
	@go get -u ./...
	@go mod tidy
	@echo "✓ Dependencies updated"

.PHONY: run
run:
	@echo "→ Running application..."
	@go run .

.PHONY: build
build:
	@echo "→ Building gollama..."
	@go build -trimpath -ldflags="-s -w" -o gollama .
	@echo "✓ Binary built: gollama"

.PHONY: test-unit
test-unit:
	@echo "→ Running unit tests: test"
	@go test -count=1 -race -v -covermode=atomic ./...
	@echo "✓ Tests passed"

.PHONY: lint
lint:
	@echo "→ Formatting code..."
	@go fmt ./...
	@goimports -w .
	@golangci-lint run --fix --timeout=5m && \
	echo "✓ Code linted"

.PHONY: test-lint
test-lint:
	@echo "→ Testing lint (dry-run): gofmt, goimports..."
	@[ -z "$$(gofmt -l -s .)" ] || (echo "✗ gofmt issues found"; exit 1)
	@[ -z "$$(goimports -l .)" ] || (echo "✗ goimports issues found"; exit 1)
	@golangci-lint run --timeout=5m
	@echo "✓ Lint passed"

.PHONY: test-vet
test-vet:
	@echo "→ Testing suspicious code: vet..."
	@go vet ./...
	@echo "✓ Testing suspicious code passed"

.PHONY: test-static-analysis
test-static-analysis:
	@echo "→ Testing static analysis: staticcheck..."
	@staticcheck ./... && \
	echo "✓ Static analysis passed"

.PHONY: test-vulnerabilities
test-vulnerabilities:
	@echo "→ Testing vulnerabilities: govulncheck..."
	@govulncheck ./... && \
	echo "✓ Vulnerability check passed"

.PHONY: test
test: test-lint test-static-analysis test-vet test-vulnerabilities test-unit

.PHONY: list
list:
	@$(MAKE) -pRrq -f $(lastword $(MAKEFILE_LIST)) : 2>/dev/null \
	| awk -v RS= -F: '/^# File/,/^# Finished Make data base/ {if ($$1 !~ "^[#.]") {print $$1}}' \
	| sort | egrep -v -e '^[^[:alnum:]]' -e '^$@$$'

.PHONY: help
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-22s\033[0m %s\n", $$1, $$2}'
