defmodule RustPortExample.Application do
  @moduledoc """
  Application module for RustPortExample.

  This module supervises the RustPortExample GenServer and provides
  application lifecycle management.
  """

  use Application

  @impl Application
  def start(_type, _args) do
    children = [
      # Start the RustPortExample GenServer
      {RustPortExample, [
        name: :rust_port_example,
        timeout: 5000,
        auto_reconnect: true
      ]}
    ]

    opts = [strategy: :one_for_one, name: RustPortExample.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
