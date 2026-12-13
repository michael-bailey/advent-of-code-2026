defmodule AdventOfCode2026.Application.Counters.CounterAgent do
  use Agent

  require Logger

  @registry AdventOfCode2026.Application.Counters.Registry

  def start_link({name, initial}) do
    Logger.info("Startinf new counter agent named #{name}")
    Agent.start_link(fn -> initial end, name: via(name))
  end

  def value(name), do: Agent.get(via(name), & &1)
  def increment(name), do: Agent.update(via(name), &(&1 + 1))

  defp via(name), do: {:via, Registry, {@registry, {:counter, name}}}

end
