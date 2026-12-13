defmodule AdventOfCode2026.Application.Counters.Server do
  @registry AdventOfCode2026.Application.Counters.Registry

  alias AdventOfCode2026.Grpc
  alias AdventOfCode2026.Application.Counters.DynamicSupervisor
  alias AdventOfCode2026.Application.Counters.CounterAgent
  alias AdventOfCode2026.Application.Counters

  alias AdventOfCode2026.Grpc.GetCountersRequest
  alias AdventOfCode2026.Grpc.GetCountersResponse

  alias AdventOfCode2026.Grpc.GetCounterValuesRequest
  alias AdventOfCode2026.Grpc.GetCounterValuesResponse
  alias AdventOfCode2026.Grpc.CounterEntry

  alias AdventOfCode2026.Grpc.IncrementRequest
  alias AdventOfCode2026.Grpc.IncrementResponse

  use GenServer
  use GRPC.Server, service: Grpc.Counters.Service

  require Logger

  @type t :: %__MODULE__{calls: non_neg_integer()}
  defstruct calls: 0

  def start_link(_) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @spec init(:ok) :: {:ok, t()}
  def init(:ok) do
    Logger.info("Starting counter manager server")
    DynamicSupervisor.start_counter("hello")
    {:ok, %__MODULE__{calls: 0}}
  end

  def get_counters(%GetCountersRequest{} = req, materialiser) do
    req
    |> GRPC.Stream.unary(materializer: materialiser)
    |> GRPC.Stream.map(fn %GetCountersRequest{} -> get_counters() end)
    |> GRPC.Stream.map(fn names -> %GetCountersResponse{names: names} end)
    |> GRPC.Stream.run()
  end

  @spec get_counter_values(AdventOfCode2026.Grpc.GetCounterValuesRequest.t(), any()) :: :noreply
  def get_counter_values(%GetCounterValuesRequest{} = req, materializer) do
    req
    |> GRPC.Stream.unary(materializer: materializer)
    |> GRPC.Stream.map(&fetch_values/1)
    |> GRPC.Stream.map(&to_response/1)
    |> GRPC.Stream.run()
  end

  def increment_counter(%IncrementRequest{} = req, materialiser) do
    Logger.info("incrementing counter")

    req
    |> GRPC.Stream.unary(materializer: materialiser)
    |> GRPC.Stream.map(&increment_counter/1)
    |> GRPC.Stream.run()
  end

  defp fetch_values(%GetCounterValuesRequest{}), do: get_all_values()

  defp to_response(values) when is_list(values) do
    %GetCounterValuesResponse{entries: Enum.map(values, &to_entry/1)}
  end

  defp to_entry({name, value}), do: %CounterEntry{name: name, value: value}

  defp get_counters() do
    Registry.select(@registry, [{{{:counter, :"$1"}, :_, :_}, [], [:"$1"]}])
    |> IO.inspect(label: "got names: ")
  end

  defp get_all_values() do
    Logger.info("getting all values")

    get_counters()
    |> Enum.map(fn name -> {name, CounterAgent.value(name)} end)
    |> IO.inspect(label: "got values")
  end

  @spec increment_counter(%IncrementRequest{}) :: %IncrementResponse{}
  def increment_counter(%IncrementRequest{name: name}) do
    Logger.info("incrementing counter")
    oldValue = Counters.CounterAgent.value(name)
    Counters.CounterAgent.increment(name)
    newValue = Counters.CounterAgent.value(name)

    %IncrementResponse{
      oldValue: oldValue,
      newValue: newValue
    }
  end

  @spec create_counter(binary()) :: :ignore | {:error, any()} | {:ok, pid()} | {:ok, pid(), any()}
  def create_counter(name), do: create_counter(name, 0)
  def create_counter(name, initial), do: Counters.DynamicSupervisor.start_counter(name, initial)

  def get_count(name), do: Counters.CounterAgent.value(name)
end
