defmodule Router do
  defstruct routes: []

  defmodule InvalidRoute do
    defexception message: "Invalid route", route: nil
  end

  def new(routes) do
    %Router{routes: routes}
  end

  def get_route(%Router{routes: routes}, path) do
    case Enum.find(routes, fn route ->
           case route.path do
             %Regex{} -> Regex.match?(route.path, path)
             str when is_binary(str) -> str == path
           end
         end) do
      nil -> raise InvalidRoute, path
      route -> route
    end
  end
end

defmodule Route do
  defstruct path: "", callback: &Route.default_callback/1

  def default_callback(_request) do
    raise ArgumentError, "Route not implemented"
  end
end
