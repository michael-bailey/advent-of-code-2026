defmodule Server do
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, %{ state: 1 }, name: __MODULE__)
  end

  @impl true
  def init(state) do
    IO.puts("server starting")
    GenServer.cast(__MODULE__, :tick)
    {:ok, state}
  end

  @impl true
  def handle_cast(:increment, state) do
    %{ state: current_state } = state
    new_state = state
      |> Map.replace(:state, current_state + 1 )
    {:noreply, new_state}
  end

  @impl true
  def handle_cast(:get_state, state) do
    IO.inspect(state)
    {:noreply, state}
  end

  @impl true
  def handle_cast(:tick, state) do
    GenServer.cast(__MODULE__, :increment)
    GenServer.cast(__MODULE__, :get_state)
    :timer.sleep(1000)
    GenServer.cast(__MODULE__, :tick)
    {:noreply, state}
  end

end
