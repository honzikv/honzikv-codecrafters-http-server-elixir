defmodule Root do
  def route() do
    %Route{
      path: "/",
      callback: &callback/2
    }
  end

  @spec callback(%Request{}, %Services.Container{}) :: %Response{}
  def callback(%Request{method: "GET"}, _service_container) do
    %Response{status_code: 200}
  end
end
