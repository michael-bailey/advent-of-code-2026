defmodule Day3 do

  @spec run(charlist()) :: nil
  def run(input) do
    processed_input = preprocess_input(input)
    size = Enum.count(processed_input)
    sizes_stream = 2..size
      |> IO.inspect(label: "Counts: ")
      |> Stream.map(fn size -> {processed_input, size} end)

    sizes_stream
      |> Task.async_stream(
        &process_size_for_input_part_1/1,
        ordered: false,
        timeout: :infinity
      )
      |> Stream.map(fn {:ok, count} -> count end)
      |> Enum.sum()
      |> IO.inspect(label: "final count part 1: ")

    sizes_stream
      |> Task.async_stream(
        &process_size_for_input_part_2/1,
        ordered: false,
        timeout: :infinity
      )
      |> Stream.map(fn {:ok, count} -> count end)
      |> Enum.sum()
      |> IO.inspect(label: "final count part 2: ")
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
    process_one_size(input, size, 0)
  end

  @spec process_size_for_input_part_2({any(), pos_integer()}) :: non_neg_integer()
  def process_size_for_input_part_2({input, size}) do
    0..size-2
      |> Enum.map(fn rotation -> process_one_size(input, size, rotation) end)
      |> Enum.sum()
  end

  @spec process_one_size(any(), pos_integer(), integer()) :: non_neg_integer()
  def process_one_size(input, size, rotation) do
    input
      |> Stream.chunk_every(size, 1, :discard)
      |> Stream.flat_map(chunk_columns(size))
      |> Stream.map(&Tuple.to_list/1)
      |> Stream.map(is_rotation_square(rotation, size))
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

  def is_rotation_square(rotation, size) do
    fn lists -> is_square(lists, rotation, size) end
  end

  def is_square(lists, 0, _length) do
    {
      lists |> List.first!() |> List.first!(),
      lists |> List.first!() |> List.last!(),
      lists |> List.last!() |> List.first!(),
      lists |> List.last!() |> List.last!(),
    } |> Tuple.to_list() |> Enum.all?(fn x -> x == :"#" end)
  end

  def is_square(lists, rotation, length) do
    {
      lists |> Enum.at(0) |> Enum.at(rotation),
      lists |> Enum.at(rotation) |> List.last!(),
      lists |> List.last!() |> Enum.at(length - rotation - 1),
      lists |> Enum.at(length - rotation - 1) |> List.first!(),
    } |> Tuple.to_list() |> Enum.all?(fn x -> x == :"#" end)
  end

  defp convert_to_atoms(list), do: list |> Enum.map(&String.to_atom/1)
end
