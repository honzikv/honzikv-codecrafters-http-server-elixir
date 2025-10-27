defmodule Http.Body do
  alias Utils.NotImplementedError

  defstruct content: "",
            content_type: "text/plain"

  defmodule MalformedBodyError do
    defexception message: "Malformed body not matching desired structure", detail: nil
  end

  @spec text_plain(binary()) :: %__MODULE__{}
  def text_plain(content) do
    %__MODULE__{content: content}
  end

  @spec content_length!(%__MODULE__{}) :: integer()
  def content_length!(%Http.Body{content: content, content_type: content_type}) do
    case content_type do
      str
      when str == "text/plain" or str == "application/octet-stream" ->
        String.length(content)

      _ ->
        raise Utils.NotImplementedError
    end
  end

  @spec headers(%__MODULE__{} | nil) :: Http.Headers.t()
  def headers(body) do
    case body do
      %Http.Body{content_type: content_type} = body ->
        %{
          "Content-Type": content_type,
          "Content-Length": content_length!(body)
        }

      _ ->
        %{}
    end
  end

  @spec parse(binary(), Http.Headers.t()) :: %__MODULE__{}
  def parse(body_contents, headers) do
    content_type = headers |> Map.get("Content-Type")
    content_length = headers |> Map.get("Content-Length")

    if content_type == nil do
      raise Http.Headers.MissingHeaderError, header_name: "Content-Type"
    end

    if content_length == nil do
      raise Http.Headers.MissingHeaderError, header_name: "Content-Length"
    end

    if Integer.parse(content_length) == :error do
      raise Http.Headers.InvalidHeaderError,
        header_string: "Invalid Content-Length format: '#{content_length}'"
    end

    {content_length, _} = Integer.parse(content_length)

    %Http.Body{
      content_type: content_type,
      content: parse_content(body_contents, content_type, content_length)
    }
  end

  defp parse_content(body_contents, content_type, content_length) do
    case content_type do
      "application/octet-stream" -> parse_octet_stream(body_contents, content_length)
      "text/plain" -> parse_octet_stream(body_contents, content_length)
      _ -> raise NotImplementedError
    end
  end

  defp parse_octet_stream(body_contents, content_length) do
    length = String.length(body_contents)

    if length != content_length do
      raise MalformedBodyError,
            "Received length #{length} instead of Content-Length: #{content_length}"
    end

    body_contents
  end

  @spec serialize_to_response(%__MODULE__{} | nil) :: binary()
  def serialize_to_response(body) do
    case body do
      %Http.Body{content: content, content_type: content_type} ->
        case content_type do
          "text/plain" -> content
          "application/octet-stream" -> content
        end

      _ ->
        ""
    end
  end
end
