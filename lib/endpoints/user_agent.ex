defmodule UserAgent do
  def route() do
    %Route{
      path: "/user-agent",
      callback: &callback/1
    }
  end

  @spec callback(%Request{}) :: %Response{}
  def callback(%Request{method: "GET", headers: headers}) do
    case Enum.find(headers, fn %Header{key: key} -> key == "User-Agent" end) do
      %Header{value: value} ->
        %Response{
          status_code: 200,
          body: Body.text_plain(value)
        }

      nil ->
        %Response{status_code: 400}
    end
  end
end
