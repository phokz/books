defmodule LibraryApp.Books.ISBNClient do
  @moduledoc """
  Client for fetching book metadata from ISBN APIs.

  Tries multiple sources in order:
  1. Czech National Library API
  2. Google Books API
  """

  require Logger

  @doc """
  Fetches book metadata for the given ISBN.

  Returns `{:ok, metadata}` on success, `{:error, reason}` on failure.

  ## Examples

      iex> fetch_metadata("978-0-13-110362-7")
      {:ok, %{
        title: "The C Programming Language",
        authors: ["Brian W. Kernighan", "Dennis M. Ritchie"],
        publisher: "Prentice Hall",
        publication_year: 1988
      }}

      iex> fetch_metadata("978-1-11-111111-1")
      {:error, :not_found}

  """
  def fetch_metadata(isbn) do
    normalized_isbn = normalize_isbn(isbn)

    with {:error, _} <- fetch_from_czech_library(normalized_isbn),
         {:error, _} <- fetch_from_google_books(normalized_isbn) do
      {:error, :not_found}
    end
  end

  @doc """
  Normalizes ISBN by removing dashes and spaces.

  ## Examples

      iex> normalize_isbn("978-0-13-110362-7")
      "9780131103627"

  """
  def normalize_isbn(isbn) do
    String.replace(isbn, ~r/[-\s]/, "")
  end

  defp fetch_from_czech_library(isbn) do
    url = "https://aleph.nkp.cz/F/?func=find-b&find_code=ISB&request=#{isbn}&local_base=nkc"

    case Req.get(url) do
      {:ok, %{status: 200, body: body}} ->
        parse_czech_library_response(body)

      {:ok, %{status: status}} ->
        Logger.warning("Czech Library API returned status #{status} for ISBN #{isbn}")
        {:error, :api_error}

      {:error, reason} ->
        Logger.warning("Czech Library API request failed: #{inspect(reason)}")
        {:error, :api_error}
    end
  end

  defp fetch_from_google_books(isbn) do
    url = "https://www.googleapis.com/books/v1/volumes?q=isbn:#{isbn}"

    case Req.get(url) do
      {:ok, %{status: 200, body: body}} ->
        parse_google_books_response(body)

      {:ok, %{status: status}} ->
        Logger.warning("Google Books API returned status #{status} for ISBN #{isbn}")
        {:error, :api_error}

      {:error, reason} ->
        Logger.warning("Google Books API request failed: #{inspect(reason)}")
        {:error, :api_error}
    end
  end

  defp parse_czech_library_response(_body) do
    # TODO: Implement Czech Library response parsing
    # This requires analyzing the HTML/XML structure of their response
    {:error, :not_implemented}
  end

  defp parse_google_books_response(body) when is_map(body) do
    case body do
      %{"totalItems" => 0} ->
        {:error, :not_found}

      %{"items" => [first_item | _]} ->
        volume_info = first_item["volumeInfo"]

        metadata = %{
          title: volume_info["title"],
          authors: volume_info["authors"] || [],
          publisher: volume_info["publisher"],
          publication_year: parse_publication_year(volume_info["publishedDate"]),
          raw: volume_info
        }

        {:ok, metadata}

      _ ->
        {:error, :not_found}
    end
  end

  defp parse_google_books_response(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, decoded} -> parse_google_books_response(decoded)
      {:error, reason} ->
        Logger.warning("Failed to parse Google Books response: #{inspect(reason)}")
        {:error, :parse_error}
    end
  end

  defp parse_publication_year(nil), do: nil

  defp parse_publication_year(date_string) do
    case String.split(date_string, "-") do
      [year | _] ->
        case Integer.parse(year) do
          {year_int, _} -> year_int
          :error -> nil
        end

      _ ->
        nil
    end
  end
end
