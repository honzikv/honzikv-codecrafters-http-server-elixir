defmodule Http do
  @methods ~w(GET POST PUT PATCH DELETE OPTIONS)
  @versions ~w(HTTP/1.0 HTTP/1.1)

  @spec valid_methods() :: [String.t()]
  def valid_methods, do: @methods

  @spec valid_versions() :: [String.t()]
  def valid_versions, do: @versions

  def get, do: "GET"
  def put, do: "PUT"
  def post, do: "POST"
  def patch, do: "PATCH"
  def delete, do: "DELETE"
  def options, do: "OPTIONS"
end

defmodule Header do
  @enforce_keys [:key, :value]
  defstruct key: "", value: ""

  defmodule InvalidHeaderError do
    defexception message: "Invalid header encountered", header_string: nil
  end

  @type t :: %__MODULE__{
          key: binary(),
          value: binary()
        }

  @spec parse_header_from_string(binary()) :: t()
  def parse_header_from_string(header_string) do
    case String.split(header_string, ":", parts: 2) do
      [key, value] -> %Header{key: String.trim(key), value: String.trim(value)}
      _ -> raise InvalidHeaderError, header_string
    end
  end
end
