# We use internal :tidewave configuration to use the local dev client.
tidewave_client_url = System.get_env("TIDEWAVE_CLIENT_URL", "http://localhost:9000")
Application.put_env(:tidewave, :client_url, tidewave_client_url, persistent: true)
System.put_env("TIDEWAVE_DEV", "true")

port = String.to_integer(System.get_env("PORT") || "9011")

Mix.install([
  {:phoenix_playground, "~> 0.1.8"},
  {:tidewave, "~> 0.5"}
])

defmodule DemoLive do
  use Phoenix.LiveView

  def mount(_params, _session, socket) do
    {:ok, assign(socket, count: 0)}
  end

  def render(assigns) do
    ~H"""
    <div style="color: #fafafa;">
      <p>Hello! 🔥</p>
      <p>Count: {@count}</p>
      <button phx-click="inc">+1</button>
      <button phx-click="dec">-1</button>
    </div>
    """
  end

  def handle_event("inc", _params, socket) do
    {:noreply, update(socket, :count, &(&1 + 1))}
  end

  def handle_event("dec", _params, socket) do
    {:noreply, update(socket, :count, &(&1 - 1))}
  end
end

defmodule Demo.Router do
  use Phoenix.Router
  import Phoenix.LiveView.Router

  pipeline :browser do
    plug :put_root_layout, html: {PhoenixPlayground.Layout, :root}
  end

  scope "/" do
    pipe_through :browser
    live "/", DemoLive
  end
end

defmodule Demo.Endpoint do
  use Phoenix.Endpoint, otp_app: :phoenix_playground
  plug Plug.Logger
  socket "/live", Phoenix.LiveView.Socket
  plug Plug.Static, from: {:phoenix, "priv/static"}, at: "/assets/phoenix"
  plug Plug.Static, from: {:phoenix_live_view, "priv/static"}, at: "/assets/phoenix_live_view"
  plug Tidewave
  socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
  plug Phoenix.LiveReloader
  plug Phoenix.CodeReloader, reloader: &PhoenixPlayground.CodeReloader.reload/2
  plug Demo.Router
end

PhoenixPlayground.start(endpoint: Demo.Endpoint, port: port, open_browser: false)
