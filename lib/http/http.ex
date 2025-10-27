defmodule Http do
  alias Utils.NotImplementedError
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

  def status_code_text(200), do: "OK"
  def status_code_text(201), do: "Created"
  def status_code_text(404), do: "Not Found"
  def status_code_text(409), do: "Conflict"
  def status_code_text(500), do: "Internal Server Error"
  def status_code_text(_), do: raise(NotImplementedError)
end
