defmodule Echo do
  def route() do
    %Route{
      path: ~r{^/echo/(?<content>.+)$},
      callback: &callback/2
    }
  end

  @spec callback(%Request{}, %Services.Container{}) :: %Response{}
  def callback(%Request{method: "GET", path: path}, _service_container) do
    %Response{
      status_code: 200,
      body: Body.text_plain(path.query_params["content"])
    }
  end
end
