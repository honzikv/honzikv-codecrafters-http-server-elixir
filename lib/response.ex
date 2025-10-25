defmodule Response do
  defstruct http_version: "1.1", status_code: 200, headers: [], body: ""

  defmodule InvalidBodyType do
    defexception message: "Invalid body type", body: nil
  end

  def serialize(%Response{http_version: version, status_code: code, headers: headers, body: body}) do
    reason_phrase = reason_text(code)

    # Format status line
    status_line = "HTTP/#{version} #{code} #{reason_phrase}\r\n"

    header_lines =
      headers
      |> add_body_headers(body)
      |> Enum.map(fn {header, value} -> "#{header}: #{value}\r\n" end)
      |> Enum.join()

    status_line <> header_lines <> "\r\n" <> (body || "")
  end

  defp reason_text(200), do: "OK"
  defp reason_text(404), do: "Not Found"
  defp reason_text(500), do: "Internal Server Error"
  defp reason_text(_), do: "Internal Server Error"

  defp body_metadata(body) do
    case body do
      str when is_binary(str) ->
        {"text/plain", String.length(str)}

      _ ->
        IO.inspect(body, label: "Invalid body_length check")
        raise InvalidBodyType, body: body
    end
  end

  defp add_body_headers(headers, body) do
    if body == nil do
      headers
    else
      {content_type, content_length} = body_metadata(body)
      headers ++ [{"Content-Type", content_type}, {"Content-Length", content_length}]
    end
  end
end
