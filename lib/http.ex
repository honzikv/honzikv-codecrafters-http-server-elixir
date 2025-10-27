defmodule Http do
  alias Utils.NotImplementedError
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

  def status_code_text(200), do: "OK"
  def status_code_text(201), do: "Created"
  def status_code_text(404), do: "Not Found"
  def status_code_text(409), do: "Conflict"
  def status_code_text(500), do: "Internal Server Error"
  def status_code_text(_), do: raise(NotImplementedError)
end

defmodule Header do
  @enforce_keys [:key, :value]
  defstruct key: "", value: ""

  defmodule InvalidHeaderError do
    defexception message: "Invalid header encountered", header_string: nil
  end

  defmodule MissingHeaderError do
    defexception message: "Missing header", header_name: nil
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
  alias Utils.NotImplementedError

  defstruct content: "",
            content_type: "text/plain"

  defmodule MalformedBodyError do
    defexception message: "Malformed body not matching desired structure", detail: nil
  end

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

  def parse(body_contents, headers) do
    find_header_value = fn headers, key ->
      Enum.find_value(headers, fn %Header{key: header_key, value: value} ->
        if(header_key == key) do
          value
        else
          nil
        end
      end)
    end

    content_type = headers |> find_header_value.("Content-Type")
    content_length = headers |> find_header_value.("Content-Length")

    if content_type == nil do
      raise Header.MissingHeaderError, header_name: "Content-Type"
    end

    if content_length == nil do
      raise Header.MissingHeaderError, header_name: "Content-Length"
    end

    if Integer.parse(content_length) == :error do
      raise Header.InvalidHeaderError,
        header_string: "Invalid Content-Length format: '#{content_length}'"
    end

    {content_length, _} = Integer.parse(content_length)

    %Body{
      content_type: content_type,
      content: parse_content(body_contents, content_type, content_length)
    }
  end

  defp parse_content(body_contents, content_type, content_length) do
    case content_type do
      "application/octet-stream" -> parse_octet_stream(body_contents, content_length)
      "text/plain" -> parse_octet_stream(body_contents, content_length)
      _ -> raise NotImplementedError
    end
  end

  defp parse_octet_stream(body_contents, content_length) do
    length = String.length(body_contents)

    if length != content_length do
      raise MalformedBodyError,
            "Received length #{length} instead of Content-Length: #{content_length}"
    end

    body_contents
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
