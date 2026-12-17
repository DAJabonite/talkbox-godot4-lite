# TalkBox Lite — Godot 4 JSON Branching Dialogue Runner (MIT)

Lightweight, zero-dependency GDScript branching dialogue runner (`dialogue_runner.gd`) supporting story flags, inventory item conditions (`require_item`, `hide_if_item`, `require_flag`), and clean JSON state export/import.

![TalkBox Preview](./preview.png)

- **Play the interactive Harbor Inn demo in your browser:** https://dajabonite.github.io/talkbox-godot4-lite/
- **Full Godot 4.2+ Starter Kit (EditorPlugin `plugin.gd`, styled `StyleBoxFlat` + `MarginContainer` typewriter UI with BBCode, `"Continue ->"` linear advance, Slot 1/2 Save/Load & Reset, Flags/Items HUD, multi-slot JSON `SaveManager`, F5-ready project — 30% Off $6.99 through Dec 31):** https://repopreflight.itch.io/talkbox-godot4-dialogue
- **December Launch Sale (-30% Off 4-Pack Bundle through Dec 31):** https://itch.io/s/239430/december-launch-sale-30-off

## Included Free Files
- `dialogue_runner.gd` — Pure GDScript `TalkBoxRunner` node with signals (`line_started`, `choices_ready`, `state_changed`, `dialogue_finished`)
- `sample_tavern.json` — Example branching quest graph
- `index.html` — Responsive browser demo running the exact same JSON graph with sandbox-safe `localStorage` + session-memory slot fallback

## License
MIT License.
