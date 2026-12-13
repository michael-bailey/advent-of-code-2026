defmodule Mix.Tasks.BuildProto do
  require Logger
  use Mix.Task

  def run([proto_file]) do
    file_name = "#{proto_file}.proto"
    Logger.info("Runnong protoc on file: #{file_name}")
    System.cmd("protoc", ["--elixir_out=plugins=grpc:./lib/grpc/", "-I./proto", file_name])
  end
end
