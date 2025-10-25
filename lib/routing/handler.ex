defmodule Handler do
  defstruct router: nil

  def new(%Router{} = router) do
    %Handler{router: router}
  end

  @spec handle(%Handler{}, %Request{}) :: %Response{}
  def handle(%Handler{router: router}, %Request{} = request) do
    try do
      # Logs the full request struct
      IO.inspect(request, label: "Parsed request")
      
      {route, request} = Router.match_route(router, request)
      # Logs the full request struct
      IO.inspect(request, label: "Routed request")

      response = route.callback.(request)
      IO.inspect(response, label: "Response")
      response
    rescue
      Router.InvalidRoute ->
        %Response{status_code: 404}

      e ->
        IO.puts("Internal server error: #{inspect(e)}")
        %Response{status_code: 500}
        raise e
    end
  end
end
