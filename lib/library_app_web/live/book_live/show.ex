defmodule LibraryAppWeb.BookLive.Show do
  use LibraryAppWeb, :live_view

  alias LibraryApp.Books

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(%{"id" => id}, _, socket) do
    {:noreply,
     socket
     |> assign(:page_title, "Book Details")
     |> assign(:book, Books.get_book!(id))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-2xl">
      <.header>
        <%= @book.title %>
        <:subtitle>Book Details</:subtitle>
        <:actions>
          <.link navigate={~p"/books/#{@book}/edit"}>
            <.button>Edit book</.button>
          </.link>
        </:actions>
      </.header>

      <.list>
        <:item title="ISBN"><%= @book.isbn %></:item>
        <:item title="Signature"><%= @book.signature %></:item>
        <:item title="Authors"><%= Enum.join(@book.authors, ", ") %></:item>
        <:item title="Publisher"><%= @book.publisher %></:item>
        <:item title="Publication Year"><%= @book.publication_year %></:item>
        <:item title="Shelf ID"><%= @book.shelf_id %></:item>
      </.list>

      <div class="mt-6">
        <.link navigate={~p"/books"} class="text-sm font-semibold leading-6 text-zinc-900">
          ← Back to catalog
        </.link>
      </div>
    </div>
    """
  end
end
