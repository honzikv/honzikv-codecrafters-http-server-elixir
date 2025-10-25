defmodule Services.FileService do
  @enforce_keys [:root_path]
  defstruct root_path: ""

  def get_file_contents(%__MODULE__{} = service, filename) do
    file_path = Path.join(service.root_path, filename)
    File.read(file_path)
  end
end
