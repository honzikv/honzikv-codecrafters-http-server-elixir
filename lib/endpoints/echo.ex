defmodule Echo do
  def route() do
    %Route{
      path: ~r{^/echo/(?<content>.+)$},
      callback: &callback/1
    }
  end

  @spec callback(%Request{}) :: %Response{}
  def callback(%Request{method: "GET", path: path}) do
    %Response{
      status_code: 200,
      body: Body.text_plain(path.query_params["content"])
    }
  end
end
