# Reports on period props

What the real things were like that our models are made after: how they look, how they work, and what isn't known. Look here before you change one of these models, or design a puzzle around one.

| Report | Our model | The real one |
| --- | --- | --- |
| [Office phone](telephone/README.md) | `scripts/models/telephone.gd` | Ericsson DBC 661, early 1990s |

## Adding one

1. Make a folder here with the name of the model's script, and write the report in its `README.md`. Follow the parts of [the phone's](telephone/README.md):
   - The table at the top: the script of our model, its names in the viewer, where it is in the game, and what the real one is.
   - **Our model:** the pictures, and the command that takes them.
   - **What it does in the game**, and where it differs from the real one.
   - **How the real one works:** the material for puzzles.
   - **How the real one looks:** measures, parts and colours. Say what is measured and what is estimated.
   - **What we don't know**, and **Sources**. Link to photos that aren't ours instead of copying them.
2. Add its pictures to `REPORTS` in `tools/viewer.gd`: from the front, above, both sides and the back, and one of each state it can be in.
3. Take them with `--report=NAME`, and add a line to the table above.
4. Name the report in the comment at the top of the model's script.
