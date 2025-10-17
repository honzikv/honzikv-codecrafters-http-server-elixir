defmodule Response do
  defstruct http_version: "1.1", status_code: 200, headers: [], body: ""

  def serialize(%Response{http_version: version, status_code: code, headers: headers, body: body}) do
    reason_phrase = reason_text(code)

    # Format status line
    status_line = "HTTP/#{version} #{code} #{reason_phrase}\r\n"

    # Format headers
    header_lines =
      headers
      |> Enum.map(fn {k, v} -> "#{k}: #{v}\r\n" end)
      |> Enum.join()

    status_line <> header_lines <> "\r\n" <> (body || "")
  end

  defp reason_text(200), do: "OK"
  defp reason_text(404), do: "Not Found"
  defp reason_text(_), do: "Internal Server Error"
end
