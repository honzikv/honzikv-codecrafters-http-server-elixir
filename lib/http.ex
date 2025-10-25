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

  def serialize_to_response(%Header{key: key, value: value}) do
    "#{key}: #{value}\r\n"
  end
end

defmodule Body do
  defstruct content: "",
            content_type: "text/plain"

  @spec text_plain(binary()) :: %__MODULE__{}
  def text_plain(content) do
    %__MODULE__{content: content}
  end

  @spec content_length!(%__MODULE__{}) :: integer()
  def content_length!(%Body{content: content, content_type: content_type}) do
    case content_type do
      str
      when str == "text/plain" or str == "application/octet-stream" ->
        String.length(content)

      _ ->
        raise Utils.NotImplementedError
    end
  end

  @spec headers(%__MODULE__{} | nil) :: [%Header{}]
  def headers(body) do
    case body do
      %Body{content_type: content_type} = body ->
        [
          %Header{key: "Content-Type", value: content_type},
          %Header{key: "Content-Length", value: content_length!(body)}
        ]

      _ ->
        []
    end
  end

  @spec serialize_to_response(%__MODULE__{} | nil) :: binary() | nil
  def serialize_to_response(body) do
    case body do
      %Body{content: content, content_type: content_type} ->
        case content_type do
          "text/plain" -> content
          "application/octet-stream" -> content
        end

      _ ->
        nil
    end
  end
end
