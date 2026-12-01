defmodule Day1 do
  def run(input) do
    count_list = input
      |> String.split("\n", trim: true)
      |> Enum.map(&String.to_integer/1)
      |> Enum.reduce(%{}, &count_frequencies/2)
      |> Map.to_list()

    count_list
      |> part1()
      |> IO.inspect(label: "Part1 Result")

    count_list
      |> part2()
      |> IO.inspect(label: "Part2 Result")
  end

  defp part1(counts) do
    counts
      |> Enum.sort_by(fn {_number, count} -> -count end)
      |> Enum.take(3)
      |> Enum.map(fn ({key, _value}) -> key end)
      |> Enum.reduce(&(&1 * &2))
  end

  defp part2(counts) do
    counts
      |> Enum.sort_by(fn {_number, count} -> count end)
      |> Enum.take(3)
      |> Enum.map(fn ({key, _value}) -> key end)
      |> Enum.reduce(&(&1 * &2))
  end

  defp count_frequencies(number, acc) do
    Map.update(acc, number, 1, fn num -> num + 1 end)
  end
end
