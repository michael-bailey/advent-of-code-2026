defmodule Day1 do
  def run(input) do
    input
      |> String.split("\n", trim: true)
      |> Enum.map(&String.to_integer/1)
      |> Enum.reduce(%{}, &count_frequencies/2)
      |> Map.to_list()
      |> Enum.sort_by(fn {_number, count} -> -count end)
      |> Enum.take(3)
      |> Enum.map(fn ({key, _value}) -> key end)
      |> Enum.reduce(&(&1 * &2))
      |> IO.inspect(label: "Result")
  end

  defp count_frequencies(number, acc) do
    Map.update(acc, number, 1, fn num -> num + 1 end)
  end
end
