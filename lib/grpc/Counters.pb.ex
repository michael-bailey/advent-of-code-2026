defmodule AdventOfCode2026.Grpc.GetCountersRequest do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.GetCountersRequest",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3
end

defmodule AdventOfCode2026.Grpc.GetCountersResponse do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.GetCountersResponse",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :names, 1, repeated: true, type: :string
end

defmodule AdventOfCode2026.Grpc.GetCounterValuesRequest do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.GetCounterValuesRequest",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3
end

defmodule AdventOfCode2026.Grpc.GetCounterValuesResponse do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.GetCounterValuesResponse",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :entries, 1, repeated: true, type: AdventOfCode2026.Grpc.CounterEntry
end

defmodule AdventOfCode2026.Grpc.CounterEntry do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.CounterEntry",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :name, 1, type: :string
  field :value, 2, type: :int64
end

defmodule AdventOfCode2026.Grpc.IncrementRequest do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.IncrementRequest",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :name, 1, type: :string
end

defmodule AdventOfCode2026.Grpc.IncrementResponse do
  @moduledoc false

  use Protobuf,
    full_name: "AdventOfCode2026.Grpc.IncrementResponse",
    protoc_gen_elixir_version: "0.16.0",
    syntax: :proto3

  field :oldValue, 1, type: :int64
  field :newValue, 2, type: :int64
end

defmodule AdventOfCode2026.Grpc.Counters.Service do
  @moduledoc false

  use GRPC.Service, name: "AdventOfCode2026.Grpc.Counters", protoc_gen_elixir_version: "0.16.0"

  rpc :getCounters,
      AdventOfCode2026.Grpc.GetCountersRequest,
      AdventOfCode2026.Grpc.GetCountersResponse

  rpc :getCounterValues,
      AdventOfCode2026.Grpc.GetCounterValuesRequest,
      AdventOfCode2026.Grpc.GetCounterValuesResponse

  rpc :incrementCounter,
      AdventOfCode2026.Grpc.IncrementRequest,
      AdventOfCode2026.Grpc.IncrementResponse
end

defmodule AdventOfCode2026.Grpc.Counters.Stub do
  @moduledoc false

  use GRPC.Stub, service: AdventOfCode2026.Grpc.Counters.Service
end
