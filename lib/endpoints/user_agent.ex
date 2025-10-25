defmodule UserAgent do
  def route() do
    %Route{
      path: "/user-agent",
      callback: &callback/1
    }
  end

  @spec callback(%Request{}) :: %Response{}
  def callback(%Request{method: "GET", headers: headers} = request) do
    IO.inspect(request, label: "request")
    header = Enum.find(headers, fn %Header{key: key} -> key == "User-Agent" end)

    case header do
      %Header{value: value} -> %Response{status_code: 200, body: value}
      nil -> %Response{status_code: 400}
    end
  end
end
