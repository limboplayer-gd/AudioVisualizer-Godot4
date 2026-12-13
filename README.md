# AudioVisualizer for Godot 4 (v1.0.0)

Lightweight `Control` node plugin for real-time audio spectrum visualization in Godot 4.x (built and tested directly on Android in Godot 4.8.stable).

[Русская документация (README_RU.md)](README_RU.md)

## Features

- Three drawing styles: `BARS`, `MIRROR`, and `CIRCLE` (with `circle_inner_ratio`)
- Peak hold indicators, configurable bar count (`8`–`64`), spacing (`gap`), and automatic width fitting for narrow bounds
- Optional `Gradient` coloring by frequency (`FREQUENCY`) or amplitude (`AMPLITUDE`)
- Automatic lookup and creation of `AudioEffectSpectrumAnalyzer` on the target audio bus
- Works with muted microphone buses (`AudioStreamMicrophone`) and adjustable sensitivity `gain_db` (`-24.0` to `36.0` dB)
- Runtime bus switching via `set_bus()`
- Live preview animation inside the Godot editor (`@tool`)

## Installation

1. Copy `addons/audio_visualizer/` into your project's `res://addons/` folder.
2. Open **Project → Project Settings → Plugins** (**Addons** in Godot 4.8+) and enable **AudioVisualizer**.
3. Add an **AudioVisualizer** node to any scene and resize it with anchors or `Size`.

## Key Properties

- **Bus Name / Auto Find Effect / Auto Add Effect / Effect Index** — selects or automatically creates `AudioEffectSpectrumAnalyzer` on the target bus.
- **Editor Animate** — toggles the preview animation in the editor viewport.
- **Appearance** — `style`, `bar_count`, `gap`, `circle_inner_ratio`, `bar_color`, `peak_color`, `color_gradient`, `gradient_mode`.
- **Audio** — `min_freq`, `max_freq`, `min_db`, `gain_db`, `rise_speed`, `fall_speed`.

## Microphone Input Notes

- Enable **Project Settings → Audio → Driver → Enable Input** (and grant microphone permission on Android).
- Route `AudioStreamMicrophone` to a separate muted bus (`Mute`) so it does not feed back through the speakers; spectrum reading still runs while muted.

## Author and Credits

Vahag Krbashyan (`LimboplayerGD`) — created in collaboration with Gemini (AI assistant).

## License

MIT License — see `LICENSE`.
