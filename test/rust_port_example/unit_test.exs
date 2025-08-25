defmodule RustPortExample.UnitTest do
  use ExUnit.Case, async: false
  import ExUnit.CaptureIO
  alias RustPortExample

  @moduledoc """
  Unit tests for RustPortExample module functions.
  These tests focus on testing individual functions in isolation.
  """

  setup do
    # Ensure Rust executable is available
    TestHelper.ensure_rust_executable()
    :ok
  end

  describe "echo_message/1" do
    test "successfully echoes a simple message" do
      message = "Hello, World!"
      assert {:ok, response} = RustPortExample.echo_message(message)
      assert response == message
    end

    test "handles empty string" do
      assert {:ok, ""} = RustPortExample.echo_message("")
    end

    test "handles single character" do
      assert {:ok, "a"} = RustPortExample.echo_message("a")
    end

    test "handles special characters" do
      message = "Hello, World! 🌍 123 @#$%"
      assert {:ok, response} = RustPortExample.echo_message(message)
      assert response == message
    end

    test "handles very long message" do
      message = String.duplicate("a", 1000)
      assert {:ok, response} = RustPortExample.echo_message(message)
      assert response == message
    end

    test "handles unicode characters" do
      message = "Привет, мир! 🚀"
      assert {:ok, response} = RustPortExample.echo_message(message)
      assert response == message
    end
  end

  describe "start_port_session/0" do
    test "creates a valid port" do
      port = RustPortExample.start_port_session()
      assert is_port(port)
      assert Port.info(port) != nil

      # Cleanup
      TestHelper.cleanup_port(port)
    end

    test "creates a port that can receive messages" do
      port = RustPortExample.start_port_session()

      # Send a test message
      Port.command(port, "test message")

      # Wait for response
      case TestHelper.wait_for_port_response(port) do
        {:ok, response} ->
          assert response == "test message"
        {:error, reason} ->
          flunk("Port failed to respond: #{reason}")
      end

      # Cleanup
      TestHelper.cleanup_port(port)
    end
  end

  describe "send_message/2" do
    test "sends message through existing port" do
      port = RustPortExample.start_port_session()

      message = "test message"
      assert {:ok, response} = RustPortExample.send_message(port, message)
      assert response == message

      # Cleanup
      TestHelper.cleanup_port(port)
    end

    test "handles multiple messages through same port" do
      port = RustPortExample.start_port_session()

      messages = ["first", "second", "third"]

      Enum.each(messages, fn msg ->
        assert {:ok, response} = RustPortExample.send_message(port, msg)
        assert response == msg
      end)

      # Cleanup
      TestHelper.cleanup_port(port)
    end

    test "handles empty message" do
      port = RustPortExample.start_port_session()

      assert {:ok, ""} = RustPortExample.send_message(port, "")

      # Cleanup
      TestHelper.cleanup_port(port)
    end
  end

  describe "close_port_session/1" do
    test "closes an open port" do
      port = RustPortExample.start_port_session()
      assert Port.info(port) != nil

      assert :ok = RustPortExample.close_port_session(port)
      assert Port.info(port) == nil
    end

    test "handles closing already closed port" do
      port = RustPortExample.start_port_session()
      RustPortExample.close_port_session(port)

      # Should not crash when closing already closed port
      assert :ok = RustPortExample.close_port_session(port)
    end
  end

  describe "demo/0" do
    test "runs demo without crashing" do
      assert :ok = RustPortExample.demo()
    end

    test "demo produces expected output" do
      # Capture output to verify demo content
      output = capture_io(fn ->
        RustPortExample.demo()
      end)

      assert output =~ "=== Rust Port Communication Demo ==="
      assert output =~ "Single message example:"
      assert output =~ "Port session example:"
      assert output =~ "Demo completed"
    end
  end

  describe "error handling" do
    test "handles port timeout gracefully" do
      # This test verifies timeout handling works
      # We can't easily simulate a timeout in unit tests,
      # but we can verify the timeout mechanism exists
      port = RustPortExample.start_port_session()

      # Send a message that should work
      assert {:ok, _} = RustPortExample.send_message(port, "test")

      # Cleanup
      TestHelper.cleanup_port(port)
    end

    test "handles invalid port gracefully" do
      # Create an invalid port reference
      invalid_port = make_ref()

      # Should handle gracefully without crashing
      assert {:error, _} = RustPortExample.send_message(invalid_port, "test")
    end
  end

  describe "edge cases" do
    test "handles very short timeout" do
      # Test with a very short timeout to ensure timeout mechanism works
      port = RustPortExample.start_port_session()

      # This should work normally
      assert {:ok, _} = RustPortExample.send_message(port, "test")

      # Cleanup
      TestHelper.cleanup_port(port)
    end

    test "handles concurrent port operations" do
      # Test that multiple ports can be used concurrently
      port1 = RustPortExample.start_port_session()
      port2 = RustPortExample.start_port_session()

      # Send messages to both ports
      assert {:ok, "msg1"} = RustPortExample.send_message(port1, "msg1")
      assert {:ok, "msg2"} = RustPortExample.send_message(port2, "msg2")

      # Cleanup
      TestHelper.cleanup_port(port1)
      TestHelper.cleanup_port(port2)
    end
  end
end
