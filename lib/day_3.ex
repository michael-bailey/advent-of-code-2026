defmodule Day3 do

  @spec run(charlist()) :: nil
  def run(input) do
    processed_input = preprocess_input(input)
    size = Enum.count(processed_input)
    sizes_stream = 2..size
      |> IO.inspect(label: "Counts: ")
      |> Stream.map(fn size -> {processed_input, size} end)
      sizes_stream |> Task.async_stream(
        &process_size_for_input_part_1/1,
        ordered: false,
        timeout: :infinity
      )
      |> Stream.map(fn {:ok, count} -> count end)
      |> Enum.sum()
      |> IO.inspect(label: "final count: ")
  end

  @spec preprocess_input([[atom()]]) :: Enumerable.t()
  def preprocess_input(input) do
    input
      |> IO.inspect(label: "input string: ")
      |> String.trim()
      |> String.split("\n")
      |> Stream.map(&String.split(&1, "", trim: true))
      |> Stream.map(&convert_to_atoms/1)
  end

  @spec process_size_for_input_part_1({any(), pos_integer()}) :: non_neg_integer()
  def process_size_for_input_part_1({input, size}) do
    process_one_size(input, size, &is_square_part_1/1)
  end

  @spec process_one_size(any(), pos_integer(), fun()) :: non_neg_integer()
  def process_one_size(input, size, is_square_fun) do
    input
      |> Stream.chunk_every(size, 1, :discard)
      |> Stream.flat_map(chunk_columns(size))
      |> Stream.map(&Tuple.to_list/1)
      |> Stream.map(is_square_fun)
      |> Enum.count(fn x -> x == true end)
  end

  @spec chunk_columns(any()) :: (any() -> list())
  def chunk_columns(size) do
    fn chunk ->
      chunk
        |> Stream.map(fn x -> Enum.chunk_every(x, size, 1, :discard) end)
        |> Stream.zip()
        |> Enum.to_list()
    end
  end

  def is_square_part_1(lists) do
    {
      lists |> List.first!() |> List.first!(),
      lists |> List.first!() |> List.last!(),
      lists |> List.last!() |> List.first!(),
      lists |> List.last!() |> List.last!(),
    } |> Tuple.to_list() |> Enum.all?(fn x -> x == :"#" end)
  end

  defp convert_to_atoms(list), do: list |> Enum.map(&String.to_atom/1)
end
