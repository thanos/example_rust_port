# Testing Guide for RustPortExample

This document provides comprehensive information about the testing strategy, test types, and how to run tests for the RustPortExample project.

## 🧪 Testing Strategy

The testing strategy follows a multi-layered approach to ensure code quality, reliability, and maintainability:

1. **Unit Tests** - Test individual functions in isolation
2. **Regression Tests** - Ensure previously working functionality continues to work
3. **Integration Tests** - Test complete workflows and system interactions
4. **Performance Tests** - Verify performance characteristics under load
5. **Error Handling Tests** - Ensure graceful handling of error conditions

## 📁 Test Structure

```
test/
├── test_helper.exs                    # Test environment setup
├── test_config.exs                    # Test-specific configuration
├── rust_port_example/
│   ├── unit_test.exs                  # Unit tests
│   ├── regression_test.exs            # Regression tests
│   └── integration_test.exs           # Integration tests
└── test_runner.exs                    # Custom test runner
```

## 🚀 Running Tests

### Using Mix (Standard)

```bash
# Run all tests
mix test

# Run specific test file
mix test test/rust_port_example/unit_test.exs

# Run tests with verbose output
mix test --trace

# Run tests with specific pattern
mix test --only "echo_message"
```

### Using Make (Recommended)

```bash
# Show available commands
make help

# Run all tests
make test

# Run specific test types
make test-unit
make test-regression
make test-integration

# Run tests with verbose output
make test-all

# Quick test run
make quick-test
```

### Using Custom Test Runner

```bash
# Run all tests
elixir test_runner.exs

# Run specific test type
elixir test_runner.exs -t unit
elixir test_runner.exs -t regression
elixir test_runner.exs -t integration

# Run with verbose output
elixir test_runner.exs -v

# Run with parallel execution
elixir test_runner.exs -p
```

## 📋 Test Types

### 1. Unit Tests (`unit_test.exs`)

Unit tests focus on testing individual functions in isolation:

- **Function Behavior**: Test each function with various inputs
- **Edge Cases**: Handle boundary conditions and unusual inputs
- **Error Conditions**: Verify proper error handling
- **Return Values**: Ensure correct output for given inputs

**Example:**
```elixir
test "echo_message returns echoed message" do
  message = "Hello, World!"
  assert {:ok, response} = RustPortExample.echo_message(message)
  assert response == message
end
```

### 2. Regression Tests (`regression_test.exs`)

Regression tests ensure that previously working functionality continues to work:

- **Stability**: Verify core functionality hasn't broken
- **Consistency**: Ensure consistent behavior across changes
- **Compatibility**: Test that existing interfaces still work
- **Performance**: Maintain performance characteristics

**Example:**
```elixir
test "echo_message still works with simple strings" do
  test_cases = ["Hello", "World", "Test message"]
  
  Enum.each(test_cases, fn message ->
    assert {:ok, response} = RustPortExample.echo_message(message)
    assert response == message
  end)
end
```

### 3. Integration Tests (`integration_test.exs`)

Integration tests verify that all components work together correctly:

- **Workflow Testing**: Test complete user workflows
- **System Interaction**: Verify port communication works end-to-end
- **Concurrent Operations**: Test multiple operations running simultaneously
- **Error Recovery**: Test system behavior under failure conditions

**Example:**
```elixir
test "full workflow with port session" do
  port = RustPortExample.start_port_session()
  
  messages = ["first", "second", "third"]
  
  Enum.each(messages, fn msg ->
    assert {:ok, response} = RustPortExample.send_message(port, msg)
    assert response == msg
  end)
  
  assert :ok = RustPortExample.close_port_session(port)
end
```

## 🔧 Test Configuration

### Test Environment

Tests run in the `test` environment with specific configurations:

```elixir
# test/test_config.exs
ExUnit.configure(
  timeout: 30_000,           # 30 second timeout for integration tests
  seed: 12345,               # Reproducible test runs
  capture_log: true,         # Capture log output
  formatters: [
    {ExUnit.CLIFormatter, colors: [enabled: false]}
  ]
)
```

### Test Helpers

The `TestHelper` module provides common utilities:

```elixir
defmodule TestHelper do
  # Ensure Rust executable is available
  def ensure_rust_executable()
  
  # Create unique test messages
  def create_test_message(prefix \\ "test")
  
  # Wait for port responses with timeout
  def wait_for_port_response(port, timeout \\ 1000)
  
  # Clean up test resources
  def cleanup_port(port)
end
```

## 🧹 Test Cleanup

### Automatic Cleanup

Tests automatically clean up resources:

```elixir
setup do
  # Ensure Rust executable is available
  TestHelper.ensure_rust_executable()
  :ok
end

# Ports are automatically closed after each test
test "port session test" do
  port = RustPortExample.start_port_session()
  # ... test code ...
  # Port is automatically cleaned up
end
```

### Manual Cleanup

For complex tests, manual cleanup is available:

```elixir
test "complex port test" do
  port = RustPortExample.start_port_session()
  
  # ... test code ...
  
  # Manual cleanup
  TestHelper.cleanup_port(port)
end
```

## 📊 Test Metrics

### Coverage

Track test coverage to ensure comprehensive testing:

```bash
# Run tests with coverage (when implemented)
make test -c
elixir test_runner.exs -c
```

### Performance

Monitor test performance:

```bash
# Run performance tests
make perf-test

# Run memory leak tests
make memory-test
```

## 🐛 Debugging Tests

### Verbose Output

Enable verbose output for debugging:

```bash
# Mix verbose output
mix test --trace

# Make verbose output
make test-all

# Test runner verbose output
elixir test_runner.exs -v
```

### Individual Test Debugging

Run specific tests for debugging:

```bash
# Run single test
mix test test/rust_port_example/unit_test.exs:25

# Run tests matching pattern
mix test --only "echo_message"
```

### Test Isolation

Tests are designed to be isolated:

- Each test runs in its own context
- Ports are created and destroyed for each test
- No shared state between tests
- Cleanup happens automatically

## 🔄 Continuous Integration

### CI Pipeline

The project includes CI-ready commands:

```bash
# Full CI pipeline
make ci

# Quick CI check
make check
```

### Pre-commit Hooks

Recommended pre-commit checks:

```bash
# Format code
make format

# Run quick tests
make quick-test

# Full quality check
make check
```

## 📈 Test Development

### Adding New Tests

1. **Unit Tests**: Add to appropriate `describe` block in `unit_test.exs`
2. **Regression Tests**: Add to `regression_test.exs` for stability verification
3. **Integration Tests**: Add to `integration_test.exs` for workflow testing

### Test Naming Convention

- Use descriptive test names that explain the scenario
- Group related tests in `describe` blocks
- Use consistent naming patterns

```elixir
describe "echo_message/1" do
  test "successfully echoes a simple message" do
    # test implementation
  end
  
  test "handles empty string" do
    # test implementation
  end
end
```

### Test Data

- Use `TestHelper.create_test_message/1` for unique test data
- Avoid hardcoded test values when possible
- Use realistic test scenarios

## 🚨 Common Issues

### Port Timeouts

If tests fail with timeout errors:

1. Ensure Rust executable is built: `make build`
2. Check system resources
3. Increase timeout in test configuration if needed

### Port Cleanup Issues

If ports aren't being cleaned up:

1. Use `TestHelper.cleanup_port/1` for manual cleanup
2. Ensure all tests properly close ports
3. Check for exceptions that might prevent cleanup

### Rust Executable Issues

If Rust executable problems occur:

1. Rebuild: `make clean-all && make build`
2. Check Rust version: `rustc --version`
3. Verify Cargo.toml configuration

## 📚 Additional Resources

- [ExUnit Documentation](https://hexdocs.pm/ex_unit/ExUnit.html)
- [Elixir Testing Best Practices](https://elixirschool.com/en/lessons/testing/)
- [Port Communication Testing](https://hexdocs.pm/elixir/Port.html)

## 🤝 Contributing

When contributing to tests:

1. Follow existing test patterns
2. Ensure tests are isolated and reliable
3. Add appropriate test coverage for new features
4. Update this documentation if needed
5. Run the full test suite before submitting

---

For questions about testing, please refer to the project documentation or create an issue in the project repository.
