defmodule Your.Pkg.HelloRequest do
  @moduledoc false

  use Protobuf,
    full_name: "your.pkg.HelloRequest",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :name, 1, type: :string
end

defmodule Your.Pkg.HelloReply do
  @moduledoc false

  use Protobuf,
    full_name: "your.pkg.HelloReply",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :message, 1, type: :string
end
