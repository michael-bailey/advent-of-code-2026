defmodule Day2 do
  def run(input) do
    atoms = input
      |> parse_to_atoms()

    atoms
      |> part1()
      |> IO.inspect(label: "Part1 Result")

    atoms
      |> part2()
      |> IO.inspect(label: "Part2 Result")
  end

  defp part1(atoms) do
      atoms |> run_program()
  end

  defp part2(atoms) do
    atoms
      |> Enum.reduce(%{}, &Day1.count_frequencies/2)
      |> Map.new(fn {key, value} -> {key, (value * 6) - 1} end)
      |> Map.values()
      |> Enum.reduce(&(&1 + &2))
  end

  defp parse_to_atoms(input) do
    input
      |> String.trim()
      |> String.split("")
      |> Enum.map(&String.to_atom/1)
      |> Enum.reject(&(&1 == :""))
  end

  defp run_program(program) do
    run_program(0, program)
  end

  defp run_program(current_count, [step_atom | rest]) do
    current_count
      |> rem(6)
      |> find_atom_in_pattern()
      |> steps_between(step_atom)
      |> Kernel.+(current_count)
      |> run_program(rest)
  end

  defp run_program(current_count, []) do
    current_count
  end

  defp find_atom_in_pattern(index) do
    [:r, :o, :y, :g, :b, :v]
      |> Enum.fetch!(index)
  end

  defp steps_between(start_atom, end_atom) do
    count_to(start_atom, end_atom, 0)
  end

  defp count_to(current_atom, target_atom, count) when current_atom == target_atom and count != 0 do
    count
  end

  defp count_to(current_atom, target_atom, count) do
    next_atom = case current_atom do
      :r -> :o
      :o -> :y
      :y -> :g
      :g -> :b
      :b -> :v
      :v -> :r
    end
    count_to(next_atom, target_atom, count + 1)
  end
end
