defmodule AdventOfCode2026.Endpoint do
  use GRPC.Endpoint

  intercept(GRPC.Server.Interceptors.Logger)

  run(AdventOfCode2026.Application.Counters.Server)
end
