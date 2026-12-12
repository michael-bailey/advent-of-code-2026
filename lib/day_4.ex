defmodule Day4 do

  def run(_input) do
    test_data = "
      rgbrgbrgbr
      ?rv
      o??v???y
      ??bg?v??
      ??b?????
      ???
    " |> String.trim() |> String.split("\n") |> Enum.map(&String.trim/1)

    test_data |> IO.inspect(label: "Test string: ")
  end
end
