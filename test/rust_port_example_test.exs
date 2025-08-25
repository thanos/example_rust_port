defmodule RustPortExampleTest do
  use ExUnit.Case
  doctest RustPortExample

  test "echo_message returns echoed message" do
    # This test requires the Rust executable to be built
    # Run: cd native/rust_port_example && cargo build --release
    case RustPortExample.echo_message("test message") do
      {:ok, response} ->
        assert response == "test message"
      {:error, reason} ->
        # Skip test if executable not found
        flunk("Rust executable not found or failed to run: #{reason}")
    end
  end

  test "port session can send multiple messages" do
    # This test requires the Rust executable to be built
    port = RustPortExample.start_port_session()

    messages = ["first", "second", "third"]

    results = Enum.map(messages, fn msg ->
      case RustPortExample.send_message(port, msg) do
        {:ok, response} -> {msg, response}
        {:error, reason} -> {msg, :error}
      end
    end)

    RustPortExample.close_port_session(port)

    # Check that we got responses for each message
    Enum.each(results, fn {msg, result} ->
      if result == :error do
        flunk("Failed to send message: #{msg}")
      else
        assert result == msg
      end
    end)
  end

  test "demo function runs without crashing" do
    # This is a basic smoke test
    assert RustPortExample.demo() == :ok
  end
end
