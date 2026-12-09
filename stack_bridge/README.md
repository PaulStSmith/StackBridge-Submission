# StackBridge application

See the repository-root README for complete setup, coach configuration, scope and challenge evidence. Run Mix commands from this directory, or use `../scripts/mix.ps1` on Windows.

To start your Phoenix server:

* From the repository root run `python scripts/setup.py`, then `python scripts/run.py` (`python3` on macOS/Linux). This includes the PDF dependency, native Codex CLI discovery/installation, SQLite and assets. System runtime prerequisites and account sign-in are documented in the root README.
* `mix setup` is the lower-level Elixir-only setup; it does not install Python dependencies, Codex CLI or OAuth credentials.

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://phoenix.hexdocs.pm/deployment.html).

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://phoenix.hexdocs.pm/overview.html
* Docs: https://phoenix.hexdocs.pm
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
