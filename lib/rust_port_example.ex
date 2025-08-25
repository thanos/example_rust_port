defmodule RustPortExample do
  @moduledoc """
  A GenServer-based Elixir package that communicates with a Rust port.

  The Rust port processes commands and returns results through a managed port connection.
  """

  use GenServer
  require Logger

  # Client API

  @doc """
  Starts the RustPortExample GenServer.

  ## Options

  - `:name` - Optional name for the GenServer (default: `__MODULE__`)
  - `:timeout` - Command timeout in milliseconds (default: 5000)
  - `:auto_reconnect` - Whether to automatically reconnect on port failure (default: true)

  ## Examples

      iex> {:ok, pid} = RustPortExample.start_link()
      iex> {:ok, pid} = RustPortExample.start_link(name: :my_rust_port)

  """
  def start_link(opts \\ []) do
    name = Keyword.get(opts, :name, __MODULE__)
    timeout = Keyword.get(opts, :timeout, 5000)
    auto_reconnect = Keyword.get(opts, :auto_reconnect, true)

    GenServer.start_link(__MODULE__, {timeout, auto_reconnect}, name: name)
  end

  @doc """
  Executes a command on the Rust executable and returns the result.

  ## Examples

      iex> RustPortExample.execute_command(:echo, ["Hello, Rust!"])
      {:ok, "Hello, Rust!"}

      iex> RustPortExample.execute_command(:reverse, ["Hello"])
      {:ok, "olleH"}

      iex> RustPortExample.execute_command(:uppercase, ["hello world"])
      {:ok, "HELLO WORLD"}

  """
  def execute_command(command, args \\ []) when is_atom(command) do
    GenServer.call(__MODULE__, {:execute_command, command, args})
  end

  @doc """
  Executes a command asynchronously.

  ## Examples

      iex> RustPortExample.execute_command_async(:echo, ["Hello, Rust!"])
      :ok

  """
  def execute_command_async(command, args \\ []) when is_atom(command) do
    GenServer.cast(__MODULE__, {:execute_command_async, command, args})
  end

  @doc """
  Echoes a message using the echo command (for backward compatibility).

  ## Examples

      iex> RustPortExample.echo_message("Hello, Rust!")
      {:ok, "Hello, Rust!"}

  """
  def echo_message(message) do
    execute_command(:echo, [message])
  end

  @doc """
  Gets the current status of the port connection.

  ## Examples

      iex> RustPortExample.status()
      %{port_open: true, last_command: :echo, auto_reconnect: true}

  """
  def status do
    GenServer.call(__MODULE__, :status)
  end

  @doc """
  Manually reconnects the port (useful if auto_reconnect is disabled).

  ## Examples

      iex> RustPortExample.reconnect()
      {:ok, :reconnected}

  """
  def reconnect do
    GenServer.call(__MODULE__, :reconnect)
  end

  @doc """
  Demonstrates the command-based port communication with various commands.
  """
  def demo do
    IO.puts("=== Rust Port Command Communication Demo ===")

    # Single command example
    IO.puts("\n1. Single command examples:")

    commands = [
      {:echo, ["Hello from Elixir!"], "Echo command"},
      {:reverse, ["Hello"], "Reverse command"},
      {:uppercase, ["hello world"], "Uppercase command"},
      {:lowercase, ["HELLO WORLD"], "Lowercase command"},
      {:count, ["one", "two", "three"], "Count command"},
      {:join, ["apple", "banana", "cherry"], "Join command"}
    ]

    Enum.each(commands, fn {command, args, description} ->
      case execute_command(command, args) do
        {:ok, response} ->
          IO.puts("   #{description}: #{command} #{Enum.join(args, " ")}")
          IO.puts("   Result: #{response}")
        {:error, reason} ->
          IO.puts("   Error in #{description}: #{reason}")
      end
    end)

    # Help command
    IO.puts("\n2. Help command:")
    case execute_command(:help) do
      {:ok, help_text} ->
        IO.puts("   Available commands:")
        IO.puts("   #{help_text}")
      {:error, reason} ->
        IO.puts("   Error getting help: #{reason}")
    end

    IO.puts("\n=== Demo completed ===")
  end

  # Server Callbacks

  @impl GenServer
  def init({timeout, auto_reconnect}) do
    Logger.info("Starting RustPortExample GenServer")

    state = %{
      port: nil,
      port_open: false,
      timeout: timeout,
      auto_reconnect: auto_reconnect,
      last_command: nil,
      pending_requests: %{}
    }

    # Try to open the port initially
    case open_port() do
      {:ok, port} ->
        Logger.info("Port opened successfully")
        {:ok, %{state | port: port, port_open: true}}

      {:error, reason} ->
        Logger.warning("Failed to open port initially: #{reason}")
        {:ok, state}
    end
  end

    @impl GenServer
  def handle_call({:execute_command, command, args}, _from, state) do
    case execute_command_internal(command, args, state) do
      {:ok, response} ->
        {:reply, {:ok, response}, %{state | last_command: command}}

      {:error, reason} ->
        {:reply, {:error, reason}, state}
    end
  end

  @impl GenServer
  def handle_call(:status, _from, state) do
    status = %{
      port_open: state.port_open,
      last_command: state.last_command,
      auto_reconnect: state.auto_reconnect,
      timeout: state.timeout
    }
    {:reply, status, state}
  end

  @impl GenServer
  def handle_call(:reconnect, _from, state) do
    case reconnect_port(state) do
      {:ok, new_state} ->
        {:reply, {:ok, :reconnected}, new_state}

      {:error, reason} ->
        {:reply, {:error, reason}, state}
    end
  end

  @impl GenServer
  def handle_call(msg, _from, state) do
    Logger.warning("Unknown call message: #{inspect(msg)}")
    {:reply, {:error, :unknown_message}, state}
  end

  @impl GenServer
  def handle_cast({:execute_command_async, command, args}, state) do
    # Execute command asynchronously and send result to self
    Task.async(fn ->
      case execute_command_internal(command, args, state) do
        {:ok, response} ->
          GenServer.cast(__MODULE__, {:async_result, command, {:ok, response}})

        {:error, reason} ->
          GenServer.cast(__MODULE__, {:async_result, command, {:error, reason}})
      end
    end)

    {:noreply, state}
  end

  @impl GenServer
  def handle_cast({:async_result, command, result}, state) do
    Logger.info("Async command #{command} completed: #{inspect(result)}")
    {:noreply, %{state | last_command: command}}
  end

  @impl GenServer
  def handle_cast(msg, state) do
    Logger.warning("Unknown cast message: #{inspect(msg)}")
    {:noreply, state}
  end

  @impl GenServer
  def handle_info({port, {:data, response}}, %{port: port} = state) do
    Logger.debug("Received response from port: #{inspect(response)}")
    {:noreply, state}
  end

  @impl GenServer
  def handle_info({port, {:exit_status, status}}, %{port: port} = state) do
    Logger.warning("Port exited with status: #{status}")

    if state.auto_reconnect do
      Logger.info("Attempting to reconnect port...")
      case reconnect_port(state) do
        {:ok, new_state} ->
          {:noreply, new_state}

        {:error, reason} ->
          Logger.error("Failed to reconnect port: #{reason}")
          {:noreply, %{state | port: nil, port_open: false}}
      end
    else
      {:noreply, %{state | port: nil, port_open: false}}
    end
  end

  @impl GenServer
  def handle_info({:EXIT, port, reason}, %{port: port} = state) do
    Logger.warning("Port process exited: #{inspect(reason)}")

    if state.auto_reconnect do
      Logger.info("Attempting to reconnect port...")
      case reconnect_port(state) do
        {:ok, new_state} ->
          {:noreply, new_state}

        {:error, reason} ->
          Logger.error("Failed to reconnect port: #{reason}")
          {:noreply, %{state | port: nil, port_open: false}}
      end
    else
      {:noreply, %{state | port: nil, port_open: false}}
    end
  end

  @impl GenServer
  def handle_info(msg, state) do
    Logger.debug("Received info message: #{inspect(msg)}")
    {:noreply, state}
  end

  @impl GenServer
  def terminate(reason, state) do
    Logger.info("Terminating RustPortExample GenServer: #{inspect(reason)}")

    if state.port && Port.info(state.port) do
      Port.close(state.port)
    end

    :ok
  end

  # Private functions

    defp execute_command_internal(command, args, state) do
    if !state.port_open || !state.port do
      {:error, "Port not open"}
    else
      # Build the command string
      command_string = if args == [] do
        Atom.to_string(command)
      else
        Atom.to_string(command) <> " " <> Enum.join(args, " ")
      end

      # Send the command to the port
      Port.command(state.port, command_string <> "\n")

      # Wait for the response
      port = state.port
      receive do
        {^port, {:data, response}} ->
          {:ok, String.trim(response)}

        {^port, {:exit_status, status}} when status != 0 ->
          {:error, "Port exited with status #{status}"}

        _ ->
          {:error, "Unexpected response from port"}
      after
        state.timeout ->
          {:error, "Timeout waiting for port response"}
      end
    end
  end

  defp open_port do
    executable_path = get_executable_path()

    case File.exists?(executable_path) do
      true ->
        try do
          port = Port.open({:spawn_executable, executable_path}, [
            :binary,
            :exit_status,
            args: []
          ])
          {:ok, port}
        rescue
          e ->
            Logger.error("Failed to open port: #{inspect(e)}")
            {:error, "Failed to open port"}
        end

      false ->
        {:error, "Rust executable not found at #{executable_path}"}
    end
  end

  defp reconnect_port(state) do
    # Close existing port if open
    if state.port && Port.info(state.port) do
      Port.close(state.port)
    end

    # Try to open new port
    case open_port() do
      {:ok, port} ->
        Logger.info("Port reconnected successfully")
        {:ok, %{state | port: port, port_open: true}}

      {:error, reason} ->
        Logger.error("Failed to reconnect port: #{reason}")
        {:error, reason}
    end
  end

  defp get_executable_path do
    # Try to find the executable in the priv directory first
    priv_path = Path.join([:code.priv_dir(:rust_port_example), "rust_port_example"])

    if File.exists?(priv_path) do
      priv_path
    else
      # Fallback to the native directory for development
      Path.join([File.cwd!(), "native", "rust_port_example", "target", "release", "rust_port_example"])
    end
  end
end
