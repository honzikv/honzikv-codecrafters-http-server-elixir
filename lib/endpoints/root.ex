defmodule Root do
  def route() do
    %Route{
      path: "/",
      callback: &Root.callback/1
    }
  end

  @spec callback(%Request{}) :: %Response{}
  def callback(%Request{method: "GET"}) do
    %Response{status_code: 200}
  end
end
