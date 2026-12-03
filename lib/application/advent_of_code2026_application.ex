defmodule AdventOfCode2026.Application do
  use Application

  def start(_type, _args) do
    children = [
      {Server, []},
    ]

    IO.puts("Starting application...")

    opts = [strategy: :one_for_one, name: AdventOfCode2026.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
