defmodule Http.Compression do
  @spec compress_body_if_supported(binary(), Http.Headers.t(), Http.Headers.t()) ::
          {binary(), Http.Headers.t()}
  def compress_body_if_supported(serialized_body, request_headers, response_headers) do
    if serialized_body == nil do
      {"", response_headers}
    else
      case request_headers |> Map.get("Accept-Encoding") do
        "gzip" ->
          gzipped = :zlib.gzip(serialized_body)

          gzip_headers = %{
            "Content-Length": String.length(gzipped),
            "Content-Encoding": "gzip"
          }

          {gzipped, Map.merge(response_headers, gzip_headers)}

        _ ->
          {serialized_body, response_headers}
      end
    end
  end
end
