defmodule Router do
  alias Request.Path

  defstruct routes: []

  defmodule InvalidRoute do
    defexception message: "Invalid route", route: nil
  end

  @spec new(list(%Route{})) :: %Router{}
  def new(routes) do
    %Router{routes: routes}
  end

  @spec match_route(%Router{}, %Request{}) :: {%Route{}, %Request{}}
  def match_route(
        %Router{routes: routes},
        %Request{path: %Path{} = path_struct} = request
      ) do
    request_path = path_struct.path

    route =
      case Enum.find(
             routes,
             fn route ->
               case route.path do
                 %Regex{} -> Regex.match?(route.path, request_path)
                 str when is_binary(str) -> str == request_path
               end
             end
           ) do
        nil -> raise InvalidRoute, route: request_path
        route -> route
      end

    case route.path do
      %Regex{} = regex_path ->
        IO.puts("Matched regex route")
        IO.inspect(route)

        case Regex.named_captures(regex_path, request_path) do
          nil ->
            raise InvalidRoute, route: request_path

          captures ->
            updated_path = %Request.Path{
              path_struct
              | query_params: Map.merge(path_struct.query_params, captures)
            }

            {route, %Request{request | path: updated_path}}
        end

      _string_path when is_binary(route.path) ->
        {route, request}
    end
  end
end
