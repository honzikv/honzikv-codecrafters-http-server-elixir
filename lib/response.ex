defmodule Response do
  defstruct http_version: "1.1",
            status_code: 200,
            headers: [],
            body: nil

  defmodule InvalidHttp.BodyType do
    defexception message: "Invalid body type", body: nil
  end

  @spec serialize(%Request{}, %__MODULE__{}) :: binary()
  def serialize(
        %Request{headers: request_headers},
        %Response{
          http_version: version,
          status_code: code,
          headers: response_headers,
          body: body
        }
      ) do
    status_line = "HTTP/#{version} #{code} #{Http.status_code_text(code)}\r\n"
    response_headers = response_headers ++ Http.Body.headers(body)
    IO.inspect(response_headers, label: "response_headers 1")
    serialized_body = Http.Body.serialize_to_response(body)

    {serialized_body, response_headers} =
      serialized_body
      |> Http.Compression.compress_body_if_supported(request_headers, response_headers)

    response =
      status_line <> Http.Headers.serialize(response_headers) <> "\r\n" <> serialized_body

    IO.inspect(response_headers, label: "response_headers 2")
    IO.inspect(response, label: "response")
    response
  end
end
