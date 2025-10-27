defmodule Files do
  def router() do
    %Router{
      routes: [
        %Route{
          path: ~r{^/files/(?<file_path>.+)$},
          function: &get_file/1,
          method: Http.get()
        },
        %Route{
          path: ~r{^/files/(?<file_path>.+)$},
          function: &post_file/1,
          method: Http.post()
        }
      ]
    }
  end

  @spec get_file(%Request{}) :: %Response{}
  def get_file(%Request{path: %Request.Path{query_params: query_params}}) do
    {:ok, file_path} = query_params |> Map.fetch("file_path")
    base_dir = root_path()

    if base_dir == nil do
      %Response{status_code: 404}
    else
      case File.read(Path.join(base_dir, file_path)) do
        {:ok, contents} ->
          %Response{
            status_code: 200,
            body: %Http.Body{
              content_type: "application/octet-stream",
              content: contents
            }
          }

        _ ->
          %Response{status_code: 404}
      end
    end
  end

  def post_file(%Request{
        path: %Request.Path{query_params: query_params},
        body: %Http.Body{content: content}
      }) do
    {:ok, file_path} = query_params |> Map.fetch("file_path")
    base_dir = root_path()
    target_path = Path.join(base_dir, file_path)

    if File.exists?(target_path) do
      %Response{status_code: 409}
    else
      File.write!(target_path, content)
      %Response{status_code: 201}
    end
  end

  defp root_path() do
    Application.get_env(:codecrafters_http_server, :directory)
  end
end
