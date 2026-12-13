defmodule AdventOfCode2026.Application do
  require Logger
  use Application

  def start(_type, _args) do
    children = [
      {AdventOfCode2026.Application.Counters.Supervisor, []},
      GrpcReflection,
      {GRPC.Server.Supervisor,
       [
         endpoint: AdventOfCode2026.Endpoint,
         port: 50051,
         start_server: true
       ]}
    ]

    Logger.info("Starting application...")

    opts = [strategy: :one_for_one, name: AdventOfCode2026.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
