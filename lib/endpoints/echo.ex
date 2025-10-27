defmodule Echo do
  def router() do
    %Router{
      routes: [
        %Route{
          path: ~r{^/echo/(?<content>.+)$},
          function: &get_echo/1,
          method: Http.get()
        }
      ]
    }
  end

  @spec get_echo(%Request{}) :: %Response{}
  def get_echo(%Request{path: path}) do
    %Response{
      status_code: 200,
      body: Http.Body.text_plain(path.query_params["content"])
    }
  end
end
