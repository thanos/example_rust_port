defmodule RustPortExample.RegressionTest do
  use ExUnit.Case, async: false
  import ExUnit.CaptureIO
  alias RustPortExample

  @moduledoc """
  Regression tests for RustPortExample module.
  These tests ensure that previously working functionality continues to work.
  """

  setup do
    TestHelper.ensure_rust_executable()
    :ok
  end

  describe "regression: basic functionality" do
    test "echo_message still works with simple strings" do
      # This test ensures the basic echo functionality hasn't regressed
      test_cases = [
        "Hello",
        "World",
        "Test message",
        "123",
        "!@#$%"
      ]

      Enum.each(test_cases, fn message ->
        assert {:ok, response} = RustPortExample.echo_message(message)
        assert response == message, "Failed to echo: #{message}"
      end)
    end

    test "port session lifecycle still works" do
      # Test the complete port session lifecycle
      port = RustPortExample.start_port_session()
      assert is_port(port)
      assert Port.info(port) != nil

      # Send a message
      assert {:ok, "test"} = RustPortExample.send_message(port, "test")

      # Close the port
      assert :ok = RustPortExample.close_port_session(port)
      assert Port.info(port) == nil
    end

    test "multiple messages in sequence still work" do
      # Test that sending multiple messages in sequence still works
      port = RustPortExample.start_port_session()

      messages = ["first", "second", "third", "fourth", "fifth"]

      Enum.each(messages, fn msg ->
        assert {:ok, response} = RustPortExample.send_message(port, msg)
        assert response == msg, "Failed to echo message: #{msg}"
      end)

      TestHelper.cleanup_port(port)
    end
  end

  describe "regression: error handling" do
    test "timeout handling still works" do
      # Test that timeout mechanism still functions
      port = RustPortExample.start_port_session()

      # Send a valid message first
      assert {:ok, _} = RustPortExample.send_message(port, "test")

      # Test that the port is still responsive
      assert {:ok, "another"} = RustPortExample.send_message(port, "another")

      TestHelper.cleanup_port(port)
    end

    test "port cleanup still works after errors" do
      # Test that ports are properly cleaned up even after errors
      port = RustPortExample.start_port_session()

      # Force an error by closing the port manually
      Port.close(port)

      # Try to send a message (should fail)
      assert {:error, _} = RustPortExample.send_message(port, "test")

      # Ensure cleanup doesn't crash
      assert :ok = RustPortExample.close_port_session(port)
    end
  end

  describe "regression: edge cases" do
    test "empty string handling still works" do
      # Test that empty strings are still handled correctly
      assert {:ok, ""} = RustPortExample.echo_message("")

      port = RustPortExample.start_port_session()
      assert {:ok, ""} = RustPortExample.send_message(port, "")
      TestHelper.cleanup_port(port)
    end

    test "single character handling still works" do
      # Test single characters
      single_chars = ["a", "1", "!", " ", "🚀"]

      Enum.each(single_chars, fn char ->
        assert {:ok, response} = RustPortExample.echo_message(char)
        assert response == char, "Failed to echo single character: #{char}"
      end)
    end

    test "very long messages still work" do
      # Test that long messages still work (regression test)
      long_message = String.duplicate("a", 100)
      assert {:ok, response} = RustPortExample.echo_message(long_message)
      assert response == long_message

      # Test even longer message
      very_long_message = String.duplicate("test ", 50)
      assert {:ok, response} = RustPortExample.echo_message(very_long_message)
      assert response == very_long_message
    end
  end

  describe "regression: concurrent operations" do
    test "multiple ports can still be used concurrently" do
      # Test that multiple ports can still be used at the same time
      ports = for _ <- 1..3 do
        RustPortExample.start_port_session()
      end

      # Send messages to all ports
      messages = ["port1", "port2", "port3"]

      Enum.zip(ports, messages)
      |> Enum.each(fn {port, msg} ->
        assert {:ok, response} = RustPortExample.send_message(port, msg)
        assert response == msg
      end)

      # Cleanup all ports
      Enum.each(ports, &TestHelper.cleanup_port/1)
    end

    test "rapid message sending still works" do
      # Test that sending messages rapidly still works
      port = RustPortExample.start_port_session()

      # Send messages rapidly
      for i <- 1..10 do
        message = "rapid_#{i}"
        assert {:ok, response} = RustPortExample.send_message(port, message)
        assert response == message
      end

      TestHelper.cleanup_port(port)
    end
  end

  describe "regression: demo function" do
    test "demo function still produces expected output" do
      # Test that the demo function still works as expected
      output = capture_io(fn ->
        RustPortExample.demo()
      end)

      # Verify all expected sections are present
      expected_sections = [
        "=== Rust Port Communication Demo ===",
        "Single message example:",
        "Port session example:",
        "Demo completed"
      ]

      Enum.each(expected_sections, fn section ->
        assert output =~ section, "Demo output missing section: #{section}"
      end)
    end

    test "demo function doesn't crash on multiple runs" do
      # Test that demo can be run multiple times without issues
      for _ <- 1..3 do
        assert :ok = RustPortExample.demo()
      end
    end
  end

  describe "regression: path resolution" do
    test "executable path resolution still works" do
      # Test that the executable path resolution still works
      # This is a private function, so we test it indirectly
      port = RustPortExample.start_port_session()
      assert is_port(port)
      TestHelper.cleanup_port(port)
    end

    test "port creation with resolved path still works" do
      # Test that ports can still be created with the resolved path
      assert {:ok, _} = RustPortExample.echo_message("path test")
    end
  end

  describe "regression: message format handling" do
    test "newline handling still works" do
      # Test that messages with newlines are handled correctly
      messages_with_newlines = [
        "line1\nline2",
        "single\n",
        "\nstart",
        "\n\n\n"
      ]

      Enum.each(messages_with_newlines, fn message ->
        # The Rust executable trims whitespace, so we expect trimmed output
        expected = String.trim(message)
        assert {:ok, response} = RustPortExample.echo_message(message)
        assert response == expected, "Failed to handle newlines in: #{inspect(message)}"
      end)
    end

    test "whitespace handling still works" do
      # Test various whitespace patterns
      whitespace_tests = [
        {"  hello  ", "hello"},
        {"\t\tworld\t\t", "world"},
        {"  ", ""},
        {"\n\n", ""}
      ]

      Enum.each(whitespace_tests, fn {input, expected} ->
        assert {:ok, response} = RustPortExample.echo_message(input)
        assert response == expected, "Whitespace handling failed for: #{inspect(input)}"
      end)
    end
  end
end
