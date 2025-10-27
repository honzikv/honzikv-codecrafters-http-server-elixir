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
    case headers |> Map.get("User-Agent") do
      str when is_binary(str) -> %Response{status_code: 200, body: Http.Body.text_plain(str)}
      _ -> %Response{status_code: 400}
    end
  end
end
