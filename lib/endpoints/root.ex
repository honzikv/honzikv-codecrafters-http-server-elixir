defmodule Root do
  def router() do
    %Router{
      routes: [
        %Route{
          path: "/",
          function: &get_root/1
        }
      ]
    }
  end

  @spec get_root(%Request{}) :: %Response{}
  def get_root(%Request{method: "GET"}) do
    %Response{status_code: 200}
  end
end
