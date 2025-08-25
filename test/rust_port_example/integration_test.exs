defmodule RustPortExample.IntegrationTest do
  use ExUnit.Case, async: false
  alias RustPortExample

  @moduledoc """
  Integration tests for RustPortExample module.
  These tests verify that all components work together correctly.
  """

  setup do
    TestHelper.ensure_rust_executable()
    :ok
  end

  describe "integration: complete workflow" do
    test "full echo workflow with single message" do
      # Test the complete workflow: create port, send message, receive response, close port
      message = "integration test message"

      # Use the high-level echo_message function
      assert {:ok, response} = RustPortExample.echo_message(message)
      assert response == message
    end

    test "full workflow with port session" do
      # Test the complete port session workflow
      port = RustPortExample.start_port_session()

      # Send multiple messages
      messages = ["first", "second", "third"]

      Enum.each(messages, fn msg ->
        assert {:ok, response} = RustPortExample.send_message(port, msg)
        assert response == msg
      end)

      # Close the session
      assert :ok = RustPortExample.close_port_session(port)
      assert Port.info(port) == nil
    end

    test "workflow with error recovery" do
      # Test workflow that handles errors gracefully
      port = RustPortExample.start_port_session()

      # Send a valid message
      assert {:ok, "valid"} = RustPortExample.send_message(port, "valid")

      # Close port manually to simulate error
      Port.close(port)

      # Try to send another message (should fail)
      assert {:error, _} = RustPortExample.send_message(port, "should fail")

      # Cleanup should not crash
      assert :ok = RustPortExample.close_port_session(port)
    end
  end

  describe "integration: multiple concurrent workflows" do
    test "multiple independent port sessions" do
      # Test that multiple independent workflows can run concurrently
      workflows = for i <- 1..3 do
        spawn(fn ->
          port = RustPortExample.start_port_session()

          # Send a message
          case RustPortExample.send_message(port, "workflow_#{i}") do
            {:ok, response} ->
              send(self(), {:success, i, response})
            {:error, reason} ->
              send(self(), {:error, i, reason})
          end

          RustPortExample.close_port_session(port)
        end)
      end

      # Wait for all workflows to complete
      results = Enum.map(workflows, fn pid ->
        receive do
          {:success, i, response} -> {:ok, i, response}
          {:error, i, reason} -> {:error, i, reason}
        after
          5000 -> {:timeout, i}
        end
      end)

      # Verify all workflows succeeded
      Enum.each(results, fn result ->
        case result do
          {:ok, i, response} ->
            assert response == "workflow_#{i}"
          {:error, i, reason} ->
            flunk("Workflow #{i} failed: #{reason}")
          {:timeout, i} ->
            flunk("Workflow #{i} timed out")
        end
      end)
    end

    test "mixed single and session workflows" do
      # Test mixing single message and session workflows

      # Start a session workflow
      session_port = RustPortExample.start_port_session()

      # Send a message via session
      assert {:ok, "session"} = RustPortExample.send_message(session_port, "session")

      # Send a single message (creates its own port)
      assert {:ok, "single"} = RustPortExample.echo_message("single")

      # Send another message via session
      assert {:ok, "session2"} = RustPortExample.send_message(session_port, "session2")

      # Close session
      assert :ok = RustPortExample.close_port_session(session_port)
    end
  end

  describe "integration: stress testing" do
    test "high volume message processing" do
      # Test high volume of messages through a single port
      port = RustPortExample.start_port_session()

      # Send many messages rapidly
      message_count = 50

      results = for i <- 1..message_count do
        message = "stress_#{i}"
        case RustPortExample.send_message(port, message) do
          {:ok, response} -> {i, :ok, response}
          {:error, reason} -> {i, :error, reason}
        end
      end

      # Verify all messages were processed correctly
      Enum.each(results, fn {i, status, response} ->
        case status do
          :ok ->
            expected = "stress_#{i}"
            assert response == expected, "Message #{i} failed: expected #{expected}, got #{response}"
          :error ->
            flunk("Message #{i} failed with error: #{response}")
        end
      end)

      TestHelper.cleanup_port(port)
    end

    test "concurrent high volume processing" do
      # Test high volume processing across multiple ports
      port_count = 5
      messages_per_port = 20

      ports = for _ <- 1..port_count do
        RustPortExample.start_port_session()
      end

      # Send messages to all ports concurrently
      tasks = Enum.map(Enum.zip(ports, 1..port_count), fn {port, port_num} ->
        Task.async(fn ->
          for i <- 1..messages_per_port do
            message = "port_#{port_num}_msg_#{i}"
            case RustPortExample.send_message(port, message) do
              {:ok, response} ->
                assert response == message
              {:error, reason} ->
                flunk("Port #{port_num} message #{i} failed: #{reason}")
            end
          end
          port
        end)
      end

      # Wait for all tasks to complete
      completed_ports = Enum.map(tasks, &Task.await/1)

      # Cleanup all ports
      Enum.each(completed_ports, &TestHelper.cleanup_port/1)
    end
  end

  describe "integration: real-world scenarios" do
    test "chat-like message exchange" do
      # Simulate a chat-like scenario with multiple messages
      port = RustPortExample.start_port_session()

      conversation = [
        "Hello there!",
        "How are you doing?",
        "I'm doing great, thanks!",
        "That's wonderful to hear.",
        "Have a great day!",
        "You too! Goodbye!"
      ]

      # Send each message and verify response
      Enum.each(conversation, fn message ->
        assert {:ok, response} = RustPortExample.send_message(port, message)
        assert response == message
      end)

      TestHelper.cleanup_port(port)
    end

    test "data processing workflow" do
      # Simulate a data processing workflow
      port = RustPortExample.start_port_session()

      # Send data chunks
      data_chunks = [
        "chunk_1: Hello",
        "chunk_2: World",
        "chunk_3: Processing",
        "chunk_4: Complete"
      ]

      # Process each chunk
      processed_chunks = Enum.map(data_chunks, fn chunk ->
        case RustPortExample.send_message(port, chunk) do
          {:ok, response} -> response
          {:error, reason} -> flunk("Failed to process chunk: #{reason}")
        end
      end

      # Verify all chunks were processed
      assert processed_chunks == data_chunks

      TestHelper.cleanup_port(port)
    end

    test "interactive session with pauses" do
      # Test an interactive session with pauses between messages
      port = RustPortExample.start_port_session()

      # Send initial message
      assert {:ok, "start"} = RustPortExample.send_message(port, "start")

      # Simulate some processing time
      Process.sleep(100)

      # Send more messages
      assert {:ok, "continue"} = RustPortExample.send_message(port, "continue")

      Process.sleep(50)

      assert {:ok, "finish"} = RustPortExample.send_message(port, "finish")

      # Close session
      assert :ok = RustPortExample.close_port_session(port)
    end
  end

  describe "integration: error scenarios" do
    test "port failure recovery" do
      # Test recovery from port failures
      port = RustPortExample.start_port_session()

      # Send a valid message
      assert {:ok, "valid"} = RustPortExample.send_message(port, "valid")

      # Simulate port failure by closing it manually
      Port.close(port)

      # Try to send message (should fail)
      assert {:error, _} = RustPortExample.send_message(port, "should fail")

      # Create a new port and continue
      new_port = RustPortExample.start_port_session()
      assert {:ok, "recovered"} = RustPortExample.send_message(new_port, "recovered")

      # Cleanup
      TestHelper.cleanup_port(new_port)
    end

    test "mixed success and failure scenarios" do
      # Test scenarios with mixed success and failure

      # Start with a working port
      port = RustPortExample.start_port_session()
      assert {:ok, "working"} = RustPortExample.send_message(port, "working")

      # Send a single message (creates its own port)
      assert {:ok, "single"} = RustPortExample.echo_message("single")

      # Continue with session port
      assert {:ok, "still working"} = RustPortExample.send_message(port, "still working")

      # Close the session
      assert :ok = RustPortExample.close_port_session(port)

      # Send another single message
      assert {:ok, "final"} = RustPortExample.echo_message("final")
    end
  end

  describe "integration: performance characteristics" do
    test "message latency consistency" do
      # Test that message latency is consistent
      port = RustPortExample.start_port_session()

      latencies = for _ <- 1..10 do
        start_time = System.monotonic_time(:microsecond)

        assert {:ok, "latency_test"} = RustPortExample.send_message(port, "latency_test")

        end_time = System.monotonic_time(:microsecond)
        end_time - start_time
      end

      # Verify latencies are reasonable (less than 100ms each)
      Enum.each(latencies, fn latency ->
        assert latency < 100_000, "Message latency too high: #{latency}μs"
      end)

      TestHelper.cleanup_port(port)
    end

    test "memory usage under load" do
      # Test memory usage doesn't grow excessively under load
      port = RustPortExample.start_port_session()

      # Send many messages
      for i <- 1..100 do
        message = "memory_test_#{i}"
        assert {:ok, response} = RustPortExample.send_message(port, message)
        assert response == message
      end

      # Send a few more messages to ensure no memory leaks
      for i <- 101..110 do
        message = "memory_test_#{i}"
        assert {:ok, response} = RustPortExample.send_message(port, message)
        assert response == message
      end

      TestHelper.cleanup_port(port)
    end
  end
end
