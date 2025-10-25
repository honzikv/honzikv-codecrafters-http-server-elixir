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
          headers: list(Header.t())
        }

  @spec parse(binary()) :: %Request{}
  def parse(content) do
    lines = String.split(content, "\r\n", trim: true)

    if length(lines) < 1 do
      raise ArgumentError, "Invalid request structure"
    end

    start_line = hd(lines)
    {method, request_target, http_version} = parse_start_line(start_line)
    path = parse_path(request_target)

    {header_lines, _body_lines} =
      lines
      |> Enum.drop(1)
      |> get_header_and_body_lines()

    headers = Enum.map(header_lines, &Header.parse_header_from_string/1)

    %Request{
      method: method,
      path: path,
      headers: headers,
      http_version: http_version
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

  def get_header_and_body_lines(lines) do
    case Enum.find_index(lines, fn line -> line == "\r\n" end) do
      nil ->
        {lines, []}

      index ->
        {before, [_separator | after_list]} = Enum.split(lines, index)
        {before, after_list}
    end
  end
end
