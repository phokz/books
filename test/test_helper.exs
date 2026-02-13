# Start ExUnit
ExUnit.start()

# Setup Ecto sandbox for database isolation
Ecto.Adapters.SQL.Sandbox.mode(LibraryApp.Repo, :manual)

# Start Wallaby for browser automation (feature tests)
# Note: Commented out until ChromeDriver is properly installed
# {:ok, _} = Application.ensure_all_started(:wallaby)
# Application.put_env(:wallaby, :base_url, LibraryAppWeb.Endpoint.url())

# Start mock services for feature tests
# Note: These will be defined once we implement the mocks
# {:ok, _} = LibraryApp.Support.Mocks.ISBNApi.start_link([])
# {:ok, _} = LibraryApp.Support.Mocks.QRScanner.start_link([])
