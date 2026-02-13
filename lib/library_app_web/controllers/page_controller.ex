defmodule LibraryAppWeb.PageController do
  use LibraryAppWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
