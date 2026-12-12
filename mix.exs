defmodule AdventOfCode2026.Project do
  use Mix.Project

  def project do
    [
      app: :advent_of_code_2026,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {AdventOfCode2026.Application, []},
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:httpoison, "~> 2.0"},
      {:grpc, "~> 0.11"},
      # {:grpc_server, "~> 0.11"},
      {:protobuf, "~> 0.14"}, # optional for import wellknown google types
      {:grpc_reflection, "~> 0.2"} # optional enable grpc reflection
    ]
  end
end
