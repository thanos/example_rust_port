# Rust Port Example

A simple Elixir package that demonstrates communication with a Rust executable through Elixir ports.

## Overview

This project shows how to:
- Create an Elixir package that opens a port to an external Rust executable
- Send messages from Elixir to Rust via the port
- Receive echoed responses back from Rust
- Handle both single-message and session-based communication

## Project Structure

```
rust_port_example/
├── lib/
│   └── rust_port_example.ex    # Main Elixir module
├── native/
│   └── rust_port_example/      # Rust executable
│       ├── Cargo.toml
│       └── src/
│           └── main.rs
├── mix.exs                      # Mix project configuration
└── README.md
```

## Prerequisites

- Elixir 1.14+ and Erlang/OTP 24+
- Rust 1.89.0+ (specified in .tool-versions)
- Mix (comes with Elixir)

## Setup

1. **Install dependencies:**
   ```bash
   mix deps.get
   ```

2. **Build the Rust executable:**
   ```bash
   cd native/rust_port_example
   cargo build --release
   cd ../..
   ```

3. **Compile the Elixir project:**
   ```bash
   mix compile
   ```

## Usage

### Interactive Elixir Shell

Start an interactive Elixir shell:

```bash
iex -S mix
```

### Basic Usage

```elixir
# Send a single message and get response
RustPortExample.echo_message("Hello, Rust!")
# Returns: {:ok, "Hello, Rust!"}

# Start a port session for multiple messages
port = RustPortExample.start_port_session()

# Send multiple messages through the same port
RustPortExample.send_message(port, "First message")
RustPortExample.send_message(port, "Second message")

# Close the port session
RustPortExample.close_port_session(port)
```

### Demo Function

Run the built-in demo to see all features in action:

```elixir
RustPortExample.demo()
```

## How It Works

1. **Port Creation**: Elixir opens a port using `Port.open/2` with `:spawn_executable`
2. **Message Sending**: Messages are sent to the Rust executable via `Port.command/2`
3. **Communication**: The Rust executable reads from stdin and writes to stdout
4. **Response Handling**: Elixir receives the response through the port's message system

## Port Communication Flow

```
Elixir → Port → Rust Executable (stdin) → Rust Processing → Rust Executable (stdout) → Port → Elixir
```

## Key Features

- **Binary Communication**: Uses `:binary` option for proper string handling
- **Error Handling**: Includes timeout and exit status handling
- **Session Management**: Supports both single-message and long-running port sessions
- **Automatic Cleanup**: Ports are properly closed after use
- **Path Resolution**: Automatically finds the Rust executable in development and production

## Development

### Adding Dependencies

To add Rust dependencies, edit `native/rust_port_example/Cargo.toml`:

```toml
[dependencies]
serde = "1.0"
serde_json = "1.0"
```

### Rebuilding

After making changes to the Rust code:

```bash
cd native/rust_port_example
cargo build --release
cd ../..
mix compile
```

## Testing

Run the tests:

```bash
mix test
```

## Production

For production deployment, the Rust executable will be automatically copied to the `priv` directory during compilation.

## Troubleshooting

### Port Not Found
- Ensure the Rust executable is built with `cargo build --release`
- Check that the executable path in `get_executable_path/0` is correct

### Communication Issues
- Verify the Rust executable is reading from stdin and writing to stdout
- Check that the port options include `:binary` for proper string handling

### Timeout Errors
- The default timeout is 5 seconds, adjust in the `receive` blocks if needed

## References

- [Elixir Ports Documentation](https://hexdocs.pm/elixir/Port.html)
- [Elixir School - Ports Tutorial](https://elixirschool.com/blog/til-ports)
- [Managing External Commands with Ports](https://tonyc.github.io/posts/managing-external-commands-in-elixir-with-ports/)

## License

This project is open source and available under the MIT License.
