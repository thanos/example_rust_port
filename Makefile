# Makefile for RustPortExample

.PHONY: help build test test-unit test-regression test-integration test-all clean clean-all run-demo run-example

# Default target
help:
	@echo "RustPortExample - Elixir-Rust Port Communication"
	@echo ""
	@echo "Available commands:"
	@echo "  build          - Build the Rust executable and compile Elixir"
	@echo "  test           - Run all tests"
	@echo "  test-unit      - Run unit tests only"
	@echo "  test-regression- Run regression tests only"
	@echo "  test-integration - Run integration tests only"
	@echo "  test-all       - Run all tests with verbose output"
	@echo "  clean          - Clean build artifacts"
	@echo "  clean-all      - Clean all artifacts including Rust target"
	@echo "  run-demo       - Run the demo function"
	@echo "  run-example    - Run the example script"
	@echo "  check          - Check code quality and run tests"
	@echo "  format         - Format Elixir code"
	@echo ""

# Build the project
build:
	@echo "🔨 Building Rust executable..."
	cd native/rust_port_example && cargo build --release
	@echo "🔨 Compiling Elixir project..."
	mix compile
	@echo "✅ Build completed!"

# Run all tests
test: build
	@echo "🧪 Running all tests..."
	mix test

# Run unit tests only
test-unit: build
	@echo "🧪 Running unit tests..."
	mix test test/rust_port_example/unit_test.exs

# Run regression tests only
test-regression: build
	@echo "🧪 Running regression tests..."
	mix test test/rust_port_example/regression_test.exs

# Run integration tests only
test-integration: build
	@echo "🧪 Running integration tests..."
	mix test test/rust_port_example/integration_test.exs

# Run all tests with verbose output
test-all: build
	@echo "🧪 Running all tests with verbose output..."
	mix test --trace

# Clean build artifacts
clean:
	@echo "🧹 Cleaning Elixir build artifacts..."
	mix clean
	@echo "✅ Clean completed!"

# Clean all artifacts including Rust target
clean-all: clean
	@echo "🧹 Cleaning Rust build artifacts..."
	cd native/rust_port_example && cargo clean
	@echo "✅ Full clean completed!"

# Run the demo function
run-demo: build
	@echo "🚀 Running demo..."
	iex -S mix -e "RustPortExample.demo()"

# Run the example script
run-example: build
	@echo "🚀 Running example script..."
	elixir examples/port_example.exs

# Check code quality and run tests
check: build
	@echo "🔍 Checking code quality..."
	mix format --check-formatted
	@echo "🧪 Running tests..."
	mix test
	@echo "✅ All checks passed!"

# Format Elixir code
format:
	@echo "🎨 Formatting Elixir code..."
	mix format
	@echo "✅ Formatting completed!"

# Install dependencies
deps:
	@echo "📦 Installing dependencies..."
	mix deps.get
	@echo "✅ Dependencies installed!"

# Full setup (install deps, build, test)
setup: deps build test
	@echo "🎉 Setup completed successfully!"

# Development workflow
dev: build
	@echo "🚀 Starting development environment..."
	iex -S mix

# Quick test (build and run basic tests)
quick-test: build
	@echo "⚡ Running quick tests..."
	mix test test/rust_port_example/unit_test.exs --max-failures=5

# Performance test
perf-test: build
	@echo "⚡ Running performance tests..."
	mix test test/rust_port_example/integration_test.exs --only performance

# Memory leak test
memory-test: build
	@echo "🧠 Running memory tests..."
	mix test test/rust_port_example/integration_test.exs --only memory

# Show project status
status:
	@echo "📊 Project Status:"
	@echo "  Elixir version: $(shell elixir --version | head -1)"
	@echo "  Rust version: $(shell rustc --version)"
	@echo "  Mix environment: $(shell mix env)"
	@echo "  Rust executable: $(shell if [ -f native/rust_port_example/target/release/rust_port_example ]; then echo "✅ Built"; else echo "❌ Not built"; fi)"
	@echo "  Elixir compiled: $(shell if [ -d _build ]; then echo "✅ Compiled"; else echo "❌ Not compiled"; fi)"

# Watch mode for development
watch: build
	@echo "👀 Starting watch mode (Ctrl+C to stop)..."
	@while true; do \
		echo "Watching for changes..."; \
		find lib test -name "*.ex" -o -name "*.exs" | entr -r make quick-test; \
	done

# Docker support (if needed)
docker-build:
	@echo "🐳 Building Docker image..."
	docker build -t rust-port-example .

docker-run:
	@echo "🐳 Running in Docker..."
	docker run -it rust-port-example

# CI/CD commands
ci: deps build test
	@echo "✅ CI pipeline completed successfully!"

# Release build
release: clean-all build
	@echo "🚀 Creating release build..."
	mix release
	@echo "✅ Release build completed!"

# Help for specific targets
test-help:
	@echo "Test Commands:"
	@echo "  make test           - Run all tests"
	@echo "  make test-unit      - Run unit tests only"
	@echo "  make test-regression- Run regression tests only"
	@echo "  make test-integration - Run integration tests only"
	@echo "  make test-all       - Run all tests with verbose output"
	@echo "  make quick-test     - Run basic tests quickly"
	@echo "  make perf-test      - Run performance tests"
	@echo "  make memory-test    - Run memory leak tests"

dev-help:
	@echo "Development Commands:"
	@echo "  make dev            - Start development environment"
	@echo "  make watch          - Watch mode for file changes"
	@echo "  make format         - Format Elixir code"
	@echo "  make check          - Run all quality checks"
	@echo "  make run-demo       - Run the demo function"
	@echo "  make run-example    - Run the example script"
