defmodule Server do
  use Application

  def start(_type, _args) do
    handler = %Handler{
      router: %Router{
        routes: [
          Root.route(),
          Echo.route(),
          UserAgent.route(),
          Files.route()
        ]
      }
    }

    Supervisor.start_link([{Task, fn -> Server.listen(handler) end}], strategy: :one_for_one)
  end

  def listen(%Handler{} = handler) do
    {:ok, socket} = :gen_tcp.listen(4221, [:binary, active: false, reuseaddr: true])
    IO.puts("Listening @ port 4221")
    accept_loop(socket, handler)
  end

  def accept_loop(socket, handler) do
    {:ok, client} = :gen_tcp.accept(socket)

    Task.start(fn ->
      {:ok, data} = :gen_tcp.recv(client, 0)
      request = Request.parse(data)
      response = Handler.handle(handler, request)
      serialized_response = Response.serialize(response)
      :gen_tcp.send(client, serialized_response)
      :gen_tcp.close(client)
    end)

    accept_loop(socket, handler)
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
