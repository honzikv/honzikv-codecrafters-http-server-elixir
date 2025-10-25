defmodule Response do
  alias ElixirLS.LanguageServer.Server.InvalidParamError
  defstruct http_version: "1.1", status_code: 200, headers: [], body: ""

  def serialize(%Response{http_version: version, status_code: code, headers: headers, body: body}) do
    reason_phrase = reason_text(code)

    # Format status line
    status_line = "HTTP/#{version} #{code} #{reason_phrase}\r\n"

    content_headers =
      if body != nil do
        {content_type, content_length} = Response.body_metadata(body)
        [{"Content-Type", content_type}, {"Content-Length", content_length}]
      else
        []
      end

    merged_headers = content_headers ++ headers

    header_lines =
      merged_headers
      |> Enum.map(fn {header, value} -> "#{header}: #{value}\r\n" end)
      |> Enum.join()

    response = status_line <> header_lines <> "\r\n" <> (body || "")
    IO.inspect(response, label: "response:")

    response
  end

  defp reason_text(200), do: "OK"
  defp reason_text(404), do: "Not Found"
  defp reason_text(500), do: "Internal Server Error"
  defp reason_text(_), do: "Internal Server Error"

  def body_metadata(body) do
    case body do
      str when is_binary(str) ->
        {"text/plain", String.length(str)}

      _ ->
        IO.inspect(body, label: "Invalid body_length check")
        raise InvalidParamError
    end
  end
end
