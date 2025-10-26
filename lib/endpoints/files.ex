defmodule Files do
  def route() do
    %Route{
      path: ~r{^/files/(?<file_path>.+)$},
      callback: &callback/1
    }
  end

  defp root_path() do
    Application.get_env(:codecrafters_http_server, :directory)
  end

  @spec callback(%Request{}) :: %Response{}
  def callback(%Request{method: "GET", path: path}) do
    {:ok, file_path} = Map.fetch(path.query_params, "file_path")
    base_dir = root_path()

    IO.inspect(base_dir, label: "base_dir")

    if base_dir == nil do
      %Response{status_code: 404}
    else
      file_path = Path.join(base_dir, file_path)
      IO.inspect(file_path, label: "sought file path")

      case File.read(file_path) do
        {:ok, contents} ->
          %Response{
            status_code: 200,
            body: %Body{
              content_type: "application/octet-stream",
              content: contents
            }
          }

        _ ->
          %Response{status_code: 404}
      end
    end
  end
end
