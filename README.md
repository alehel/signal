# Signal

Something glows in the dark. There are no instructions. Tap it, and it starts teaching you its language: first counting, then sums, then true and false. When you can read it, it tells you what it has been trying to say.

Built with Godot 4.7 (Compatibility renderer, so it also exports to the web and to phones). Everything is drawn and synthesised in code, so the project has no image or audio assets.

## Running it

Open the folder in Godot 4.7 and press Play, or:

```sh
godot --path .
```

Debug flags go after `--`:

| Flag | What it does |
| --- | --- |
| `--autoplay` | Plays the whole thing by itself, answering one question wrong on purpose to exercise the "explain again" path. Quits at the end. |
| `--fast` | Runs at 4× speed. |
| `--returning` | Starts as a returning visitor. (Outside autoplay, the real save in `user://signal.cfg` decides this.) |
| `--shots=DIR` | Saves screenshots of key moments to `DIR`. Needs a real renderer, so it doesn't work with `--headless`. |
| `--phone` | On desktop, opens a portrait window so you can try the phone layout. |

A full smoke test takes about a minute:

```sh
godot --headless --path . -- --autoplay --fast
```

## Desktop and phone

The layout follows the shape of the window. A landscape window, such as the desktop app or a browser on a computer, uses a 1280×720 design size. A portrait window, such as a phone, uses 540×960. Both stretch to fill the screen, and the layout switches when you resize the window across square. On desktop the window opens landscape at three quarters of the screen, and there is a fullscreen button next to the sound button.

Everything can be played with a mouse or a finger. On a keyboard:

| Key | What it does |
| --- | --- |
| Space or Enter | Tap, the same as clicking the background. While a question is waiting, the first press moves onto the glyph keys. |
| Arrow keys or Tab | Move between the glyph keys. |
| L | Open or close "Decoded so far". |
| M | Turn sound on or off. |
| Esc | Close "Decoded so far", or leave fullscreen. |
| F11 or Alt+Enter | Toggle fullscreen. On a Mac, use the window's green button. |

## How it's put together

| File | Role |
| --- | --- |
| `scripts/glyphs.gd` | The alphabet. Stroke definitions on a 100×100 grid, plus each glyph's meaning and pitch. |
| `scripts/transmission.gd` | The story. One function per chapter, plus helpers such as `show_line()` and `ask()`. |
| `scripts/token.gd` | One word on the line: a glyph, counting dots, or a blank to fill. |
| `scripts/stage.gd` | Lays out the line of tokens in the middle of the screen. |
| `scripts/starfield.gd` | Stars, the glowing core, ripples and beams. |
| `scripts/synth.gd` | Bells, blips, the drone and the final swell, rendered to small WAVs at startup. |
| `scripts/keyboard.gd` | The row of glyph keys you answer with. |
| `scripts/lexicon.gd` | The "Decoded so far" sheet. |
| `scripts/main.gd` | Builds the screen, picks the desktop or phone layout, handles taps and keys, saves progress, starts the transmission. |
| `reference/signal.html` | The original browser prototype. |

## Growing the language

1. **Add a glyph** in `glyphs.gd`: give it strokes in `strokes_for()`, then add it to `ORDER`, `MEANING` and `PITCH`.
2. **Teach it** in a new chapter in `transmission.gd`. Most chapters follow the same pattern. First, demonstrate a few times with `show_line()`; for example, `_sum(2, 2, 5)` followed by `append({"g": "no", "gap": true})` shows a false sum. Then check understanding with `ask(line, options, answer)`, which doesn't move on until the player gets it right. Finally, call `main.learn([...])` to add the new glyphs to the lexicon.
3. **Call the chapter** from `run()`.

A line is a list of small dictionaries: `{"g": "n3", "d": 3}` is the glyph for three with three dots under it; `{"slot": true}` is the blank the player fills. `token.gd` lists the other keys.
