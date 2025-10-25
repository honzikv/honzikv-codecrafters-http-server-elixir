defmodule Response do
  defstruct http_version: "1.1",
            status_code: 200,
            headers: [],
            body: nil

  defmodule InvalidBodyType do
    defexception message: "Invalid body type", body: nil
  end

  @spec serialize(%__MODULE__{}) :: binary()
  def serialize(%Response{
        http_version: version,
        status_code: code,
        headers: headers,
        body: body
      }) do
    status_line = "HTTP/#{version} #{code} #{reason_text(code)}\r\n"

    header_lines =
      (headers ++ Body.headers(body))
      |> Enum.map(&Header.serialize_to_response/1)
      |> Enum.join()

    status_line <>
      header_lines <>
      "\r\n" <>
      (Body.serialize_to_response(body) || "")
  end

  defp reason_text(200), do: "OK"
  defp reason_text(404), do: "Not Found"
  defp reason_text(500), do: "Internal Server Error"
  defp reason_text(_), do: "Internal Server Error"
end
