defmodule Http do
  @methods ~w(GET POST PUT PATCH DELETE OPTIONS)
  @versions ~w(HTTP/1.0 HTTP/1.1)

  @spec valid_methods() :: [String.t()]
  def valid_methods, do: @methods

  @spec valid_versions() :: [String.t()]
  def valid_versions, do: @versions

  def get, do: "GET"
  def put, do: "PUT"
  def post, do: "POST"
  def patch, do: "PATCH"
  def delete, do: "DELETE"
  def options, do: "OPTIONS"

end
