defmodule LibraryApp.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      LibraryAppWeb.Telemetry,
      LibraryApp.Repo,
      {DNSCluster, query: Application.get_env(:library_app, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: LibraryApp.PubSub},
      # Start a worker by calling: LibraryApp.Worker.start_link(arg)
      # {LibraryApp.Worker, arg},
      # Start to serve requests, typically the last entry
      {LibraryAppWeb.Endpoint, phoenix_sync: Phoenix.Sync.plug_opts()}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: LibraryApp.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    LibraryAppWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
