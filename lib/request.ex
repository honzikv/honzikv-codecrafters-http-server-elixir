defmodule Request do
  defstruct method: nil, request_target: nil, http_version: nil, path: nil, query_params: nil

  @supported_methods MapSet.new(["GET"])
  @supported_http_versions MapSet.new(["HTTP/1.0", "HTTP/1.1"])

  def parse(content) do
    lines = String.split(content, "\r\n", trim: true)

    if length(lines) < 1 do
      raise ArgumentError, "Invalid request structure"
    end

    request_line = hd(lines)
    {method, request_target, http_version} = parse_request_line(request_line)

    {path, query_params} = parse_path_and_query_params(request_target)

    %Request{
      method: method,
      request_target: path,
      http_version: http_version,
      path: path,
      query_params: query_params
    }
  end

  defp parse_request_line(request_line) do
    request_parts = String.split(request_line, " ")

    if length(request_parts) != 3 do
      raise ArgumentError,
            "Invalid request line structure, expected format <method> <request-target> <protocol>, got: " <>
              request_line
    end

    [method, request_target, http_version] = request_parts

    unless MapSet.member?(@supported_methods, method) do
      raise ArgumentError,
            "Invalid method, expected one of: #{inspect(@supported_methods)} got: #{method}"
    end

    unless MapSet.member?(@supported_http_versions, http_version) do
      raise ArgumentError,
            "Unsupported HTTP version, supported versions: #{inspect(@supported_http_versions)} got: #{http_version}"
    end

    {method, request_target, http_version}
  end

  defp parse_path_and_query_params(request_target) do
    {path, query_string} =
      case String.split(request_target, "?", parts: 2) do
        [path, query_string] -> {path, query_string}
        [path] -> {path, ""}
      end

    query_params = URI.decode(query_string)
    {path, query_params}
  end
end
