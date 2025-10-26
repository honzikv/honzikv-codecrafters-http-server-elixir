defmodule Router do
  alias Request.Path

  @enforce_keys [:routes]
  defstruct routes: []

  defmodule InvalidRoute do
    defexception message: "Invalid route", route: nil
  end

  @spec match_route(%Router{}, %Request{}) :: {%Route{}, %Request{}} | nil
  def match_route(
        %Router{routes: routes},
        %Request{
          method: request_method,
          path:
            %Path{
              path: request_path,
              query_params: query_params
            } = path_struct
        } = request
      ) do
    route =
      Enum.find(
        routes,
        fn route ->
          if route.method != request_method do
            false
          else
            case(route.path) do
              %Regex{} -> Regex.match?(route.path, request_path)
              str when is_binary(str) -> str == request_path
            end
          end
        end
      )

    case route do
      nil ->
        nil

      route ->
        case route.path do
          %Regex{} = regex_path ->
            case Regex.named_captures(regex_path, request_path) do
              nil ->
                nil

              captures ->
                updated_path = %Request.Path{
                  path_struct
                  | query_params: Map.merge(query_params, captures)
                }

                {route, %Request{request | path: updated_path}}
            end

          _string_path when is_binary(route.path) ->
            {route, request}
        end
    end
  end
end
