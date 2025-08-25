# Test configuration for RustPortExample

# Configure test environment
ExUnit.configure(
  # Set test timeout to 30 seconds for integration tests
  timeout: 30_000,

  # Set seed for reproducible test runs
  seed: 12345,

  # Enable capture of IO for testing output
  capture_log: true,

  # Configure test formatter
  formatters: [
    {ExUnit.CLIFormatter, colors: [enabled: false]}
  ]
)

# Test-specific configuration
config :rust_port_example,
  # Test timeout settings
  test_timeout: 1000,

  # Test message settings
  test_message_prefix: "test_",

  # Test port settings
  test_port_options: [
    :binary,
    :exit_status
  ]

# Configure test logging
config :logger,
  level: :warn,
  compile_time_purge_matching: [
    [level_lower_than: :warn]
  ]
