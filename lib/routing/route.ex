defmodule Route do
  defstruct path: "", callback: &Route.callback/1

  def callback(_request) do
    raise ArgumentError, "Route not implemented"
  end
end
