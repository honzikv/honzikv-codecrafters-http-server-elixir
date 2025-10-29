defmodule Http.Headers do
  @type header_value :: binary() | integer()
  @type t :: %{atom() => header_value()}

  defmodule InvalidHeaderError do
    defexception message: "Invalid header encountered", header_string: nil
  end

  defmodule MissingHeaderError do
    defexception message: "Missing header", header_name: nil
  end

  @spec parse_headers(list(binary())) :: t()
  def parse_headers(header_lines) do
    Map.new(header_lines, fn header_string ->
      case String.split(header_string, ":", parts: 2) do
        [key, value] -> {String.trim(key), String.trim(value)}
        _ -> raise InvalidHeaderError, header_string
      end
    end)
  end

  @spec serialize(t()) :: binary()
  def serialize(headers) do
    headers
    |> Enum.map(fn {key, value} -> "#{key}: #{value}\r\n" end)
    |> Enum.join()
  end

  def connection_close_header(headers) do
    case headers|> Map.get("Connection") do
      "close" -> %{"Connection": "close"}
      _ -> %{}
    end
  end
end
