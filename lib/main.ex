defmodule Server do
  use Application

  def start(_type, _args) do
    handler = Handler.new([Root, Echo, UserAgent, Files])
    Supervisor.start_link([{Task, fn -> Server.listen(handler) end}], strategy: :one_for_one)
  end

  def listen(%Handler{} = handler) do
    {:ok, socket} = :gen_tcp.listen(4221, [:binary, active: false, reuseaddr: true])
    IO.puts("Listening on port 4221")
    accept_loop(socket, handler)
  end

  def accept_loop(socket, handler) do
    case :gen_tcp.accept(socket) do
      {:ok, client} -> Task.start(fn -> handle_client(client, handler, socket) end)
      err -> IO.inspect(err, label: "error when accepting TCP connection")
    end

    accept_loop(socket, handler)
  end

  def handle_client(client, handler, socket) do
    case :gen_tcp.recv(client, 0) do
      {:ok, data} ->
        request = Request.parse(data)
        response = Handler.handle(handler, request)
        serialized_response = Response.serialize(request, response)
        :gen_tcp.send(client, serialized_response)

        if Request.connection_close_header?(request) do
          IO.puts("Received Connection: close header, closing socket")
          :gen_tcp.close(socket)
        else
          IO.puts("Reusing connection")
          handle_client(client, handler, socket)
        end

      {:error, :timeout} ->
        :gen_tcp.close(socket)

      {:error, :closed} ->
        :ok
    end
  end
end

defmodule CLI do
  def main(args) do
    {:ok, _pid} = Application.ensure_all_started(:codecrafters_http_server)
    parse_and_set_cli_args(args)

    Process.sleep(:infinity)
  end

  defp parse_and_set_cli_args(args) do
    {opts, _, _} = OptionParser.parse(args, switches: [directory: :string])
    Application.put_env(:codecrafters_http_server, :directory, Keyword.get(opts, :directory))
  end
end
