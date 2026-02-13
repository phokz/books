defmodule LibraryAppWeb.BookLive.Index do
  use LibraryAppWeb, :live_view
  import Phoenix.Sync.LiveView

  alias LibraryApp.Books
  alias LibraryApp.Books.Book

  @impl true
  def mount(_params, _session, socket) do
    {:ok, sync_stream(socket, :books, Book)}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Library Catalog")
    |> assign(:book, nil)
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "Add Book")
    |> assign(:book, %Book{})
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Book")
    |> assign(:book, Books.get_book!(id))
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    book = Books.get_book!(id)
    {:ok, _} = Books.delete_book(book)

    {:noreply, stream_delete(socket, :books, book)}
  end

  @impl true
  def handle_info({:sync, event}, socket) do
    {:noreply, sync_stream_update(socket, event)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.header>
      Library Catalog
      <:actions>
        <.link patch={~p"/books/new"}>
          <.button>Add Book</.button>
        </.link>
      </:actions>
    </.header>

    <.table
      id="books"
      rows={@streams.books}
      row_click={fn {_id, book} -> JS.navigate(~p"/books/#{book}") end}
    >
      <:col :let={{_id, book}} label="Title"><%= book.title %></:col>
      <:col :let={{_id, book}} label="Authors"><%= Enum.join(book.authors, ", ") %></:col>
      <:col :let={{_id, book}} label="ISBN"><%= book.isbn %></:col>
      <:col :let={{_id, book}} label="Signature"><%= book.signature %></:col>
      <:col :let={{_id, book}} label="Publisher"><%= book.publisher %></:col>
      <:col :let={{_id, book}} label="Year"><%= book.publication_year %></:col>
      <:action :let={{_id, book}}>
        <div class="sr-only">
          <.link navigate={~p"/books/#{book}"}>Show</.link>
        </div>
        <.link navigate={~p"/books/#{book}/edit"}>Edit</.link>
      </:action>
      <:action :let={{id, book}}>
        <.link
          phx-click={JS.push("delete", value: %{id: book.id}) |> hide("##{id}")}
          data-confirm="Are you sure?"
        >
          Delete
        </.link>
      </:action>
    </.table>
    """
  end
end
