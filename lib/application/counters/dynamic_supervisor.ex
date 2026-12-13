defmodule AdventOfCode2026.Application.Counters.DynamicSupervisor do
  use DynamicSupervisor

  alias AdventOfCode2026.Application.Counters

  def start_link(_) do
    DynamicSupervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  def init(:ok) do
    DynamicSupervisor.init(strategy: :one_for_one)
  end

  @spec start_counter(String.t()) :: DynamicSupervisor.on_start_child()
  def start_counter(name) do
    start_counter(name, 0)
  end

  @spec start_counter(String.t(), integer()) :: DynamicSupervisor.on_start_child()
  def start_counter(name, initial) do
    DynamicSupervisor.start_child(__MODULE__, {Counters.CounterAgent, {name, initial}})
  end
end
