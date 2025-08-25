ExUnit.start()

# Test helper module for common test utilities
defmodule TestHelper do
  @moduledoc """
  Helper functions for testing the Rust port communication.
  """

  @doc """
  Ensures the Rust executable is built and available for testing.
  """
  def ensure_rust_executable do
    executable_path = get_executable_path()

    unless File.exists?(executable_path) do
      IO.puts("Building Rust executable for tests...")
      build_rust_executable()
    end

    executable_path
  end

  @doc """
  Gets the path to the Rust executable.
  """
  def get_executable_path do
    Path.join([File.cwd!(), "native", "rust_port_example", "target", "release", "rust_port_example"])
  end

  @doc """
  Builds the Rust executable.
  """
  def build_rust_executable do
    Mix.shell().cmd("cd native/rust_port_example && cargo build --release", quiet: true)
  end

  @doc """
  Creates a test message with a unique identifier.
  """
  def create_test_message(prefix \\ "test") do
    "#{prefix}_#{System.monotonic_time()}"
  end

  @doc """
  Waits for a port response with timeout.
  """
  def wait_for_port_response(port, timeout \\ 1000) do
    receive do
      {^port, {:data, response}} ->
        {:ok, response}
      {^port, {:exit_status, status}} when status != 0 ->
        {:error, "Port exited with status #{status}"}
      _ ->
        {:error, "Unexpected response from port"}
    after
      timeout ->
        {:error, "Timeout waiting for port response"}
    end
  end

  @doc """
  Cleans up test resources.
  """
  def cleanup_port(port) do
    if Port.info(port) do
      Port.close(port)
    end
    :ok
  end
end
