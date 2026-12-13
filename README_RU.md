# AudioVisualizer для Godot 4 (v1.0.0)

Лёгкий плагин с нодой `Control` для визуализации аудиоспектра в реальном времени в Godot 4.x (создан и протестирован прямо на Android в Godot 4.8.stable).

[English documentation (README.md)](README.md)

## Возможности

- Три стиля отрисовки: `BARS`, `MIRROR` и `CIRCLE` (с настройкой `circle_inner_ratio`)
- Индикаторы пиков, настраиваемое количество полос (`8`–`64`), зазор (`gap`) и автоматическая подгонка ширины под узкие границы
- Необязательная раскраска через `Gradient` по частоте (`FREQUENCY`) или амплитуде (`AMPLITUDE`)
- Автоматический поиск и добавление `AudioEffectSpectrumAnalyzer` на целевую аудиошину
- Работа с замьюченными шинами микрофона (`AudioStreamMicrophone`) и регулировка чувствительности `gain_db` (`-24.0` … `36.0` дБ)
- Переключение шины во время выполнения через `set_bus()`
- Живая анимация предпросмотра прямо в редакторе Godot (`@tool`)

## Установка

1. Скопируйте папку `addons/audio_visualizer/` в каталог `res://addons/` вашего проекта.
2. Откройте **Project → Project Settings → Plugins** (**Addons** в Godot 4.8+) и включите **AudioVisualizer**.
3. Добавьте ноду **AudioVisualizer** на любую сцену и задайте ей размер через якоря или `Size`.

## Основные параметры

- **Bus Name / Auto Find Effect / Auto Add Effect / Effect Index** — выбор или автоматическое создание `AudioEffectSpectrumAnalyzer` на нужной шине.
- **Editor Animate** — включение и отключение анимации предпросмотра во вьюпорте редактора.
- **Appearance** — `style`, `bar_count`, `gap`, `circle_inner_ratio`, `bar_color`, `peak_color`, `color_gradient`, `gradient_mode`.
- **Audio** — `min_freq`, `max_freq`, `min_db`, `gain_db`, `rise_speed`, `fall_speed`.

## Ввод с микрофона

- Включите **Project Settings → Audio → Driver → Enable Input** (и выдайте разрешение на микрофон на Android).
- Направьте `AudioStreamMicrophone` на отдельную заглушенную шину (`Mute`), чтобы не было обратной связи в динамиках; чтение спектра продолжает работать и на замьюченной шине.

## Автор и благодарности

Vahag Krbashyan (`LimboplayerGD`) — создано совместно с Gemini (ИИ-ассистент).

## Лицензия

Лицензия MIT — подробности в файле `LICENSE`.
