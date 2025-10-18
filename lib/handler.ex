defmodule Handler do

  defstruct router: nil

  def new(%Router{} = router) do
    %Handler{router: router}
  end

  def handle(%Handler{router: router}, %Request{path: path} = _request) do
    try do
      _route_fn = Router.get_route(router, path)
      %Response{status_code: 200}
    rescue
      Router.InvalidRoute ->
        %Response{status_code: 404}
      end
  end

end
