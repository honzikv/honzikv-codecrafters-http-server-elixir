defmodule UserAgent do
  def router() do
    %Router{
      routes: [
        %Route{
          path: "/user-agent",
          function: &get_user_agent/1,
          method: Http.get()
        }
      ]
    }
  end

  @spec get_user_agent(%Request{}) :: %Response{}
  def get_user_agent(%Request{method: "GET", headers: headers}) do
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
