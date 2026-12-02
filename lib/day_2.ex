defmodule Day2 do
  def run(input) do
    input
      |> parse_to_atoms()
      |> run_program()
      |> IO.inspect(label: "Parsed Program")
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
    steps = current_count
      |> IO.inspect(label: "current pos:")
      |> rem(6)
      |> IO.inspect(label: "current step: ")
      |> find_atom_in_pattern()
      |> IO.inspect(label: "curret atom: ")
      |> steps_between(step_atom)
      |> IO.inspect(label: "moving steps: ")

    run_program(current_count+steps, rest)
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

  def count_to(current_atom, target_atom, count) when current_atom == target_atom and count != 0 do
    count
  end

  def count_to(current_atom, target_atom, count) do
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
