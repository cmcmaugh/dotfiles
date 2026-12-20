## Python environment

This machine runs Ubuntu with Nix Home Manager.

- Use `uv` for Python environments and project dependencies.
- For projects with `pyproject.toml`, use `uv sync`, `uv add`, and `uv run`.
- Run Python commands as `uv run python ...` when a uv project is present.
- Run tests as `uv run pytest` when applicable.
- Run tox through the Home Manager `toxu` command, not `uv run tox`.
  `toxu` uses tox-uv and the Nix CodeArtifact keyring; `uv run tox` can
  select a project's `.venv/bin/keyring` without the CodeArtifact plugin.
- For requirements-based projects, create `.venv` with
  `uv venv --python <required-version>`.
- Never run bare `pip`: `/usr/bin/pip` belongs to Ubuntu Python, while
  `python` normally resolves to the Nix-managed Python.
- Never use `sudo pip`.
- Do not install project libraries into the Nix-managed Python.
- Before changing an environment, inspect `pyproject.toml`, `uv.lock`,
  `.python-version`, `requirements*.txt`, and the existing `.venv`.
- If the intended interpreter is unclear, check `command -v python`,
  `python --version`, and `uv python list`.
