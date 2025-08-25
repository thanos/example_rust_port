#!/usr/bin/env elixir

# Example script demonstrating Rust port communication
# Run with: elixir examples/port_example.exs

# Ensure the module is loaded
Code.require_file("lib/rust_port_example.ex")

defmodule PortExample do
  def run do
    IO.puts("🚀 Starting Rust Port Communication Example\n")

    # Example 1: Single message
    IO.puts("📤 Sending single message...")
    case RustPortExample.echo_message("Hello from Elixir!") do
      {:ok, response} ->
        IO.puts("✅ Received: #{response}")
      {:error, reason} ->
        IO.puts("❌ Error: #{reason}")
        IO.puts("💡 Make sure to build the Rust executable first:")
        IO.puts("   cd native/rust_port_example && cargo build --release")
        return
    end

    IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

    # Example 2: Port session
    IO.puts("🔌 Starting port session...")
    port = RustPortExample.start_port_session()

    messages = [
      "First message",
      "Second message",
      "Third message",
      "Final message"
    ]

    Enum.each(messages, fn msg ->
      IO.puts("📤 Sending: #{msg}")
      case RustPortExample.send_message(port, msg) do
        {:ok, response} ->
          IO.puts("✅ Echoed: #{response}")
        {:error, reason} ->
          IO.puts("❌ Error: #{reason}")
      end
      IO.puts("")
    end)

    IO.puts("🔌 Closing port session...")
    RustPortExample.close_port_session(port)

    IO.puts("\n🎉 Example completed successfully!")
  end
end

# Run the example
PortExample.run()
