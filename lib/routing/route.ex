defmodule Route do
  defstruct path: "", method: "", function: &Route.function/1

  def function(_request) do
    raise ArgumentError, "Route not implemented"
  end
end
