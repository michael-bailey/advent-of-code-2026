defmodule Day3 do
  def run(input) do
    processed_input = input
      |> preprocess_input()
      |> process_input()
      |> IO.inspect(label: "Processed Input")


    processed_input
      |> part1()
      |> IO.inspect(label: "Part1 Result")
  end

  defp preprocess_input(input) do
    input
      |> String.trim()
      |> String.split("\n")
      |> Enum.map(&String.split(&1, "", trim: true))
      |> Enum.map(&convert_to_atoms/1)
  end

  defp convert_to_atoms(list), do: list |> Enum.map(&String.to_atom/1)

  defp process_input(input) do
    %{
      rows: input |> Enum.count(),
      columns: input |> List.first() |> Enum.count(),
      data: input
    }
  end

  defp part1(input) do
    input
      |> count_tree_grids(input.rows -1, 0)
  end

  defp count_tree_grids(%{rows: rows, data: data} = input, size, count) do
    # This function is not implemented yet

    IO.puts(size)

    count_tree_grids(input, size - 1, count + 1)
  end

  defp count_tree_grids(%{rows: rows} = input, 1) do
    0
  end
end
