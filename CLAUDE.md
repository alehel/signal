# Signal

`README.md` says how the project is put together, how to run it and how to test it.

## Reports on period props

`reference/props/` has reports on the real things that some models are made after. `reference/props/README.md` lists them.

- When asked to research a prop, or to build one from a report, follow `reference/props/README.md`.
- Read the report before you change such a model, or design a puzzle that uses it.
- **When you change how a model with a report looks, take its pictures again in the same commit**, look at them, and update the report if it no longer fits:

  ```sh
  godot --path . --windowed tools/viewer.tscn -- --report=telephone
  ```

- When you change what it does in the game, update "What it does in the game" in its report too.
