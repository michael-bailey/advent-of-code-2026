defmodule AdventOfCode2026.Application.Counters.Supervisor do
  use Supervisor

  require Logger
  alias AdventOfCode2026.Application.Counters

  @registry AdventOfCode2026.Application.Counters.Registry

  def start_link(_) do
    Supervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    Logger.info("Starting counters supervisor")

    children = [
      {Registry, keys: :unique, name: @registry},
      {Counters.DynamicSupervisor, Counters.DynamicSupervisor},
      {Counters.Server, Counters.Server}
    ]

    Supervisor.init(children, strategy: :rest_for_one)
  end
end
