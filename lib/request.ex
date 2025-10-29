defmodule Request do
  defmodule Path do
    @enforce_keys [:path, :query_params, :request_target]
    defstruct path: "",
              # query params can be further enriched when we have
              # paths like /path/{arg1}/{arg2}, which gets handled
              # by a middleware
              query_params: Map.new(),
              request_target: ""

    @type t :: %__MODULE__{
            path: binary(),
            query_params: %{binary() => binary()},
            request_target: binary()
          }

    def empty, do: %Path{path: "", query_params: Map.new(), request_target: ""}
  end

  @enforce_keys [:method, :path, :http_version, :headers]
  defstruct method: Http.get(),
            path: Path.empty(),
            http_version: "HTTP/1.1",
            # TODO implement later
            body: nil,
            headers: []

  @type t :: %__MODULE__{
          method: binary(),
          path: Path.t(),
          http_version: binary(),
          body: nil | binary() | %{},
          headers: %{binary() => binary()}
        }

  @spec parse(binary()) :: %Request{}
  def parse(content) do
    lines =
      String.split(content, "\r\n", trim: false)

    IO.inspect(lines, label: "lines")

    if length(lines) < 1 do
      raise ArgumentError, "Invalid request structure"
    end

    start_line =
      lines
      |> hd
      |> String.trim()

    {method, request_target, http_version} = parse_start_line(start_line)
    path = parse_path(request_target)

    {header_contents, body_contents} =
      lines
      |> Enum.drop(1)
      # Remove prepended \r\n from each string, only keeping the sole \r\n string if it exists
      # The sole \r\n string is used to find the body
      |> get_header_and_body_content()

    headers = Http.Headers.parse_headers(header_contents)

    %Request{
      method: method,
      path: path,
      headers: headers,
      http_version: http_version,
      body:
        if body_contents != nil do
          Http.Body.parse(body_contents, headers)
        else
          nil
        end
    }
  end

  defp parse_start_line(request_line) do
    request_parts = String.split(request_line, " ")

    if length(request_parts) != 3 do
      raise ArgumentError,
            "Invalid request line structure, expected format <method> <request-target> <protocol>, got: " <>
              request_line
    end

    [method, request_target, http_version] = request_parts

    unless Enum.member?(Http.valid_methods(), method) do
      raise ArgumentError,
            "Invalid method, expected one of: #{inspect(Http.valid_methods())} got: #{method}"
    end

    unless Enum.member?(Http.valid_versions(), http_version) do
      raise ArgumentError,
            "Unsupported HTTP version, supported versions: #{inspect(Http.valid_versions())} got: #{http_version}"
    end

    {method, request_target, http_version}
  end

  defp parse_path(request_target) do
    {path, query_params} =
      case String.split(request_target, "?", parts: 2) do
        [path, query_string] -> {path, URI.decode_query(query_string)}
        [path] -> {path, %{}}
      end

    %Path{
      path: path,
      query_params: query_params,
      request_target: request_target
    }
  end

  defp get_header_and_body_content(lines) do
    case Enum.find_index(lines, fn line -> line == "" end) do
      # no body
      nil ->
        {lines, nil}

      index ->
        {headers, [_empty | body]} = Enum.split(lines, index)

        body = Enum.join(body)
        body = if body == "", do: nil, else: body
        {headers, body}
    end
  end

  def connection_close_header?(%Request{headers: headers}) do
    case Map.get(headers, "Connection") do
      "close" -> true
      _ -> false
    end
  end
end
