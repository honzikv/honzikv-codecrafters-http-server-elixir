defmodule Handler do
  @enforce_keys [:router, :services]
  defstruct router: nil, services: nil

  def new(%Router{} = router, %Services.Container{} = container) do
    %Handler{router: router, services: container}
  end

  @spec handle(%Handler{}, %Request{}) :: %Response{}
  def handle(%Handler{router: router}, %Request{} = request) do
    try do
      # Logs the full request struct
      IO.inspect(request, label: "Parsed request")

      {route, request} = Router.match_route(router, request)
      # Logs the full request struct
      IO.inspect(request, label: "Routed request")

      route.callback.(request)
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
