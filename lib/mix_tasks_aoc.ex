defmodule Mix.Tasks.Aoc do
  use Mix.Task

  def run([day]) do
    Mix.Task.run("app.start")

    # Make request to get day input data
    url = "https://adventofcode.com/2026/day/#{day}/input"
    { :ok, %{ body: body, status_code: status_code} } = HTTPoison.get(url, %{}, hackney: cookies())
    if status_code == 200 do
      IO.puts("Successfully fetched input data.")
    else
      IO.puts("Failed to fetch input data. Status code: #{status_code}")
      IO.puts("Response body: #{body}")
      Kernel.exit(0)
    end


    module = Module.concat([:"Day#{day}"])
    IO.puts("Running #{module}.run()...")

    module.run(body)
  end

  defp cookies() do
    # Replace with your actual session cookie value
    [cookie: [
      "session=#{File.read!("./session.txt")}",
    ]]
  end
end
