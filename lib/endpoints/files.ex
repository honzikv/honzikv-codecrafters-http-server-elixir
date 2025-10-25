defmodule Files do
  alias Services.FileService

  def route() do
    %Route{
      path: ~r{^/files/(?<file_path>.+)$},
      callback: &callback/2
    }
  end

  @spec callback(%Request{}, %Services.Container{}) :: %Response{}
  def callback(%Request{method: "GET", path: path}, %Services.Container{
        file_service: file_service
      }) do
    with {:ok, file_path} <- Map.fetch(path.query_params, "file_path"),
         {:ok, file_contents} <-
           Services.FileService.get_file_contents(
             file_service,
             file_path
           ) do
      %Response{
        status_code: 200,
        body: %Body{
          content_type: "application/octet-stream",
          content: file_contents
        }
      }
    else
      _ ->
        %Response{
          status_code: 200,
          body: path.query_params["content"]
        }
    end
  end
end
