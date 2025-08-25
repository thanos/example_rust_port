#!/usr/bin/env elixir

# Test Runner for RustPortExample
# Usage: elixir test_runner.exs [options]

defmodule TestRunner do
  @moduledoc """
  Test runner for running different types of tests with various options.
  """

  def main do
    {options, _} = OptionParser.parse!(System.argv(),
      strict: [
        type: :string,
        verbose: :boolean,
        coverage: :boolean,
        parallel: :boolean
      ],
      aliases: [
        t: :type,
        v: :verbose,
        c: :coverage,
        p: :parallel
      ]
    )

    run_tests(options)
  end

  def run_tests(options) do
    test_type = options[:type] || "all"
    verbose = options[:verbose] || false
    coverage = options[:coverage] || false
    parallel = options[:parallel] || false

    IO.puts("🧪 Running #{test_type} tests for RustPortExample")
    IO.puts("=" <> String.duplicate("=", 50))

    # Ensure Rust executable is built
    ensure_rust_executable()

    case test_type do
      "unit" -> run_unit_tests(verbose, parallel)
      "regression" -> run_regression_tests(verbose, parallel)
      "integration" -> run_integration_tests(verbose, parallel)
      "all" -> run_all_tests(verbose, parallel)
      _ ->
        IO.puts("❌ Unknown test type: #{test_type}")
        IO.puts("Available types: unit, regression, integration, all")
        System.halt(1)
    end

    if coverage do
      generate_coverage_report()
    end

    IO.puts("\n✅ Test run completed!")
  end

  def run_unit_tests(verbose, parallel) do
    IO.puts("\n📋 Running Unit Tests...")

    test_files = [
      "test/rust_port_example/unit_test.exs"
    ]

    run_test_files(test_files, verbose, parallel)
  end

  def run_regression_tests(verbose, parallel) do
    IO.puts("\n📋 Running Regression Tests...")

    test_files = [
      "test/rust_port_example/regression_test.exs"
    ]

    run_test_files(test_files, verbose, parallel)
  end

  def run_integration_tests(verbose, parallel) do
    IO.puts("\n📋 Running Integration Tests...")

    test_files = [
      "test/rust_port_example/integration_test.exs"
    ]

    run_test_files(test_files, verbose, parallel)
  end

  def run_all_tests(verbose, parallel) do
    IO.puts("\n📋 Running All Tests...")

    test_files = [
      "test/rust_port_example/unit_test.exs",
      "test/rust_port_example/regression_test.exs",
      "test/rust_port_example/integration_test.exs"
    ]

    run_test_files(test_files, verbose, parallel)
  end

  def run_test_files(test_files, verbose, parallel) do
    # Set environment variables for tests
    System.put_env("MIX_ENV", "test")

    if verbose do
      System.put_env("EXUNIT_VERBOSE", "true")
    end

    if parallel do
      System.put_env("EXUNIT_PARALLEL", "true")
    end

    # Run tests using Mix
    Mix.shell().cmd("mix test #{Enum.join(test_files, " ")}",
      quiet: !verbose,
      error_on_failure: true
    )
  end

  def ensure_rust_executable do
    executable_path = Path.join([File.cwd!(), "native", "rust_port_example", "target", "release", "rust_port_example"])

    unless File.exists?(executable_path) do
      IO.puts("🔨 Building Rust executable...")
      Mix.shell().cmd("cd native/rust_port_example && cargo build --release", quiet: true)

      unless File.exists?(executable_path) do
        IO.puts("❌ Failed to build Rust executable")
        System.halt(1)
      end

      IO.puts("✅ Rust executable built successfully")
    end
  end

  def generate_coverage_report do
    IO.puts("\n📊 Generating coverage report...")

    # This would integrate with a coverage tool like ExCoveralls
    # For now, just indicate it's not implemented
    IO.puts("⚠️  Coverage reporting not yet implemented")
  end

  def print_usage do
    IO.puts("""
    Test Runner for RustPortExample

    Usage: elixir test_runner.exs [options]

    Options:
      -t, --type TYPE        Test type: unit, regression, integration, all (default: all)
      -v, --verbose          Enable verbose output
      -c, --coverage         Generate coverage report
      -p, --parallel         Enable parallel test execution
      -h, --help            Show this help message

    Examples:
      elixir test_runner.exs                    # Run all tests
      elixir test_runner.exs -t unit           # Run only unit tests
      elixir test_runner.exs -t integration -v # Run integration tests with verbose output
      elixir test_runner.exs -c                # Run all tests with coverage
    """)
  end
end

# Run the test runner
if System.argv() == ["--help"] || System.argv() == ["-h"] do
  TestRunner.print_usage()
else
  TestRunner.main()
end
