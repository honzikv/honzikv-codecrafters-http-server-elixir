defmodule Http.Compression do
  @spec compress_body_if_supported(binary(), Http.Headers.t(), Http.Headers.t()) ::
          {binary(), Http.Headers.t()}
  def compress_body_if_supported(serialized_body, request_headers, response_headers) do
    if serialized_body == nil do
      {"", response_headers}
    else
      encoding_schemes =
        (request_headers
         |> Map.get("Accept-Encoding") or "")
        |> String.split(",")
        |> Enum.map(&String.trim/1)

      case encoding_schemes do
        schemes when is_list(schemes) and length(schemes) > 0 ->
          case get_compression_scheme_fn(encoding_schemes) do
            {:ok, compression_fn, compression_fn_name} ->
              compressed = compression_fn.(serialized_body)

              compression_headers = %{
                "Content-Length": String.length(compressed),
                "Content-Encoding": compression_fn_name
              }

              {compressed, Map.merge(response_headers, compression_headers)}

            {:fail} ->
              {serialized_body, response_headers}
          end

        _ ->
          {serialized_body, response_headers}
      end
    end
  end

  defp get_compression_scheme_fn(compression_schemes) do
    compression_schemes_set = MapSet.new(compression_schemes)

    cond do
      MapSet.member?(compression_schemes_set, "gzip") ->
        {:ok, &:zlib.gzip/1, "gzip"}

      true ->
        {:fail}
    end
  end
end
