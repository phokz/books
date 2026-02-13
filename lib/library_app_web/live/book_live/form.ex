defmodule LibraryAppWeb.BookLive.Form do
  use LibraryAppWeb, :live_view

  alias LibraryApp.Books
  alias LibraryApp.Books.ISBNClient

  @impl true
  def mount(params, _session, socket) do
    book =
      case params do
        %{"id" => id} -> Books.get_book!(id)
        _ -> %Books.Book{}
      end

    {:ok,
     socket
     |> assign(:book, book)
     |> assign(:fetching_metadata, false)
     |> assign(:form, to_form(Books.change_book(book)))}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    assign(socket, :page_title, "Add Book")
  end

  defp apply_action(socket, :edit, %{"id" => _id}) do
    assign(socket, :page_title, "Edit Book")
  end

  @impl true
  def handle_event("validate", %{"book" => book_params}, socket) do
    # Check if ISBN changed and should fetch metadata
    socket =
      if should_fetch_metadata?(socket, book_params) do
        send(self(), {:fetch_isbn_metadata, book_params["isbn"]})
        assign(socket, :fetching_metadata, true)
      else
        socket
      end

    changeset =
      socket.assigns.book
      |> Books.change_book(normalize_authors(book_params))
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_info({:fetch_isbn_metadata, isbn}, socket) do
    case ISBNClient.fetch_metadata(isbn) do
      {:ok, metadata} ->
        # Merge fetched metadata with current form data
        current_form = socket.assigns.form

        updated_params = %{
          "isbn" => isbn,
          "title" => metadata.title || current_form[:title].value,
          "authors" => metadata.authors || current_form[:authors].value,
          "publisher" => metadata.publisher || current_form[:publisher].value,
          "publication_year" => metadata.publication_year || current_form[:publication_year].value
        }

        changeset =
          socket.assigns.book
          |> Books.change_book(updated_params)

        {:noreply,
         socket
         |> assign(:fetching_metadata, false)
         |> assign(:form, to_form(changeset))
         |> put_flash(:info, "Book metadata fetched successfully")}

      {:error, _reason} ->
        {:noreply,
         socket
         |> assign(:fetching_metadata, false)
         |> put_flash(:info, "Could not fetch metadata. Please enter details manually.")}
    end
  end

  defp should_fetch_metadata?(socket, book_params) do
    isbn = book_params["isbn"]
    previous_isbn = socket.assigns.form[:isbn].value

    # Fetch if ISBN is present, has changed, and looks valid
    isbn != nil && isbn != "" && isbn != previous_isbn && String.length(isbn) >= 10
  end

  def handle_event("save", %{"book" => book_params}, socket) do
    save_book(socket, socket.assigns.live_action, normalize_authors(book_params))
  end

  defp save_book(socket, :edit, book_params) do
    case Books.update_book(socket.assigns.book, book_params) do
      {:ok, _book} ->
        {:noreply,
         socket
         |> put_flash(:info, "Book updated successfully")
         |> push_navigate(to: ~p"/books")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_book(socket, :new, book_params) do
    case Books.create_book(book_params) do
      {:ok, _book} ->
        {:noreply,
         socket
         |> put_flash(:info, "Book created successfully")
         |> push_navigate(to: ~p"/books")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp normalize_authors(%{"authors" => authors} = params) when is_binary(authors) do
    authors_list =
      authors
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    Map.put(params, "authors", authors_list)
  end

  defp normalize_authors(params), do: params

  defp format_authors(nil), do: ""
  defp format_authors(authors) when is_list(authors), do: Enum.join(authors, ", ")
  defp format_authors(authors), do: authors

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-2xl">
      <.header>
        <%= @page_title %>
        <:subtitle>Use this form to manage book records in your library.</:subtitle>
      </.header>

      <.form for={@form} id="book-form" phx-change="validate" phx-submit="save" class="mt-8">
        <div class="space-y-4">
          <div>
            <.input field={@form[:isbn]} type="text" label="ISBN" phx-debounce="500" />
          </div>

          <div>
            <.input field={@form[:signature]} type="text" label="Signature" />
          </div>

          <div :if={@fetching_metadata} class="rounded-md bg-blue-50 p-4">
            <p class="text-sm text-blue-700">Fetching book metadata...</p>
          </div>

          <div>
            <.input field={@form[:title]} type="text" label="Title" required />
          </div>

          <div>
            <.input
              field={@form[:authors]}
              type="text"
              label="Authors (comma-separated)"
              value={format_authors(@form[:authors].value)}
            />
          </div>

          <div>
            <.input field={@form[:publisher]} type="text" label="Publisher" />
          </div>

          <div>
            <.input field={@form[:publication_year]} type="number" label="Publication Year" />
          </div>

          <div>
            <.input field={@form[:shelf_id]} type="text" label="Shelf ID" />
          </div>
        </div>

        <div class="mt-6 flex items-center justify-between gap-6">
          <.link navigate={~p"/books"} class="text-sm font-semibold leading-6 text-zinc-900">
            Cancel
          </.link>
          <.button phx-disable-with="Saving...">Save Book</.button>
        </div>
      </.form>
    </div>
    """
  end
end
