defmodule Files do
  def router() do
    %Router{
      routes: [
        %Route{
          path: ~r{^/files/(?<file_path>.+)$},
          function: &get_file/1,
          method: Http.get()
        }
      ]
    }
  end

  @spec get_file(%Request{}) :: %Response{}
  def get_file(%Request{path: %Request.Path{query_params: query_params}}) do
    {:ok, file_path} = Map.fetch(query_params, "file_path")
    base_dir = root_path()

    if base_dir == nil do
      %Response{status_code: 404}
    else
      case File.read(Path.join(base_dir, file_path)) do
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

  defp root_path() do
    Application.get_env(:codecrafters_http_server, :directory)
  end
end
