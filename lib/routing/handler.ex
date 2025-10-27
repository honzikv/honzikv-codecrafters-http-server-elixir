defmodule Handler do
  @enforce_keys [:routers]
  defstruct routers: []

  def new(modules) do
    %Handler{routers: Enum.map(modules, fn module -> module.router() end)}
  end

  @spec handle(%Handler{}, %Request{}) :: %Response{}
  def handle(
        %Handler{routers: routers},
        %Request{path: %Request.Path{path: request_path}} = request
      ) do
    try do
      match =
        Enum.find_value(routers, fn router ->
          Router.match_route(router, request)
        end)

      case match do
        nil ->
          %Response{
            status_code: 404,
            body: Http.Body.text_plain("Path '#{request_path} not found")
          }

        {%Route{} = route, %Request{} = modified_request} ->
          IO.inspect(modified_request, label: "Routed request")
          IO.inspect(route, label: "Route")
          route.function.(modified_request)
      end
    rescue
      e ->
        IO.puts("Internal server error: #{inspect(e)}")
        IO.puts(Exception.format(:error, e, __STACKTRACE__))
        %Response{status_code: 500}
    end
  end
end
