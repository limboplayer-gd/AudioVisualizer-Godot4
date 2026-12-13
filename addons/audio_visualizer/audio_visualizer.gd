@tool
@icon("res://addons/audio_visualizer/icon.svg")
class_name AudioVisualizer
extends Control

enum Style { BARS, MIRROR, CIRCLE }
enum GradientMode { FREQUENCY, AMPLITUDE }

@export var bus_name: StringName = &"Master"
@export var auto_find_effect: bool = true
@export var auto_add_effect: bool = true
@export var effect_index: int = 0
@export var editor_animate: bool = true

@export_group("Appearance")
@export var style: Style = Style.BARS:
	set(value):
		style = value
		queue_redraw()
@export_range(8, 64) var bar_count: int = 24:
	set(value):
		bar_count = value
		_resize_buffers()
		queue_redraw()
@export var gap: float = 4.0:
	set(value):
		gap = value
		queue_redraw()
@export_range(0.15, 0.75) var circle_inner_ratio: float = 0.45:
	set(value):
		circle_inner_ratio = value
		queue_redraw()
@export var bar_color: Color = Color(0.25, 0.85, 1.0):
	set(value):
		bar_color = value
		queue_redraw()
@export var peak_color: Color = Color(1.0, 0.45, 0.35):
	set(value):
		peak_color = value
		queue_redraw()
@export var color_gradient: Gradient:
	set(value):
		if color_gradient != null and color_gradient.changed.is_connected(queue_redraw):
			color_gradient.changed.disconnect(queue_redraw)
		color_gradient = value
		if color_gradient != null:
			color_gradient.changed.connect(queue_redraw)
		queue_redraw()
@export var gradient_mode: GradientMode = GradientMode.FREQUENCY:
	set(value):
		gradient_mode = value
		queue_redraw()

@export_group("Audio")
@export var min_freq: float = 40.0
@export var max_freq: float = 14000.0
@export var min_db: float = 60.0
@export var rise_speed: float = 22.0
@export var fall_speed: float = 8.0
@export_range(-24.0, 36.0, 0.5) var gain_db: float = 0.0

var _spectrum: AudioEffectSpectrumAnalyzerInstance
var _heights: PackedFloat32Array
var _peaks: PackedFloat32Array
var _preview_time: float = 0.0

func _ready() -> void:
	_resize_buffers()
	if Engine.is_editor_hint():
		_fill_editor_preview(0.0)
		queue_redraw()
		return
	_resolve_spectrum()

func _resolve_spectrum() -> void:
	_spectrum = null
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return

	var target_idx := effect_index
	if auto_find_effect:
		target_idx = -1
		for i in AudioServer.get_bus_effect_count(bus_idx):
			if AudioServer.get_bus_effect(bus_idx, i) is AudioEffectSpectrumAnalyzer:
				target_idx = i
				break

	if target_idx == -1 and auto_add_effect:
		var analyzer := AudioEffectSpectrumAnalyzer.new()
		analyzer.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
		AudioServer.add_bus_effect(bus_idx, analyzer)
		target_idx = AudioServer.get_bus_effect_count(bus_idx) - 1

	if target_idx >= 0 and target_idx < AudioServer.get_bus_effect_count(bus_idx):
		_spectrum = AudioServer.get_bus_effect_instance(
			bus_idx, target_idx
		) as AudioEffectSpectrumAnalyzerInstance

func _resize_buffers() -> void:
	_heights.resize(bar_count)
	_peaks.resize(bar_count)
	if Engine.is_editor_hint():
		_fill_editor_preview(_preview_time)

func _fill_editor_preview(t_offset: float) -> void:
	for i in bar_count:
		var t := float(i) / maxf(float(bar_count - 1), 1.0)
		var wave := 0.2 + 0.65 * absf(sin(t * PI * 2.5 - t_offset * 3.0))
		_heights[i] = wave
		if wave >= _peaks[i]:
			_peaks[i] = minf(wave + 0.08, 1.0)
		else:
			_peaks[i] = maxf(wave, _peaks[i] - 0.015)

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if editor_animate:
			_preview_time += delta
			_fill_editor_preview(_preview_time)
			queue_redraw()
		return

	if _spectrum == null:
		return

	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return

	var is_muted := AudioServer.is_bus_mute(bus_idx)
	var peak_db := maxf(
		AudioServer.get_bus_peak_volume_left_db(bus_idx, 0),
		AudioServer.get_bus_peak_volume_right_db(bus_idx, 0)
	)
	var silent := (not is_muted) and (peak_db < -120.0)

	var ratio := max_freq / min_freq
	for i in bar_count:
		var target := 0.0
		if not silent:
			var f0 := min_freq * pow(ratio, float(i) / bar_count)
			var f1 := min_freq * pow(ratio, float(i + 1) / bar_count)
			var mag := _spectrum.get_magnitude_for_frequency_range(f0, f1)
			var energy := mag.length()
			var db := linear_to_db(maxf(energy, 0.000001)) + gain_db
			target = clampf((min_db + db) / min_db, 0.0, 1.0)

		var speed := rise_speed if target > _heights[i] else fall_speed
		_heights[i] = lerpf(_heights[i], target, clampf(speed * delta, 0.0, 1.0))

		if _heights[i] >= _peaks[i]:
			_peaks[i] = _heights[i]
		else:
			_peaks[i] = maxf(_heights[i], _peaks[i] - delta * 0.65)

	queue_redraw()

func _sample_bar_color(index: int, amplitude: float) -> Color:
	if color_gradient == null:
		return bar_color
	var t := (
		float(index) / maxf(float(bar_count - 1), 1.0)
		if gradient_mode == GradientMode.FREQUENCY
		else clampf(amplitude, 0.0, 1.0)
	)
	return color_gradient.sample(t)

func _draw() -> void:
	if bar_count <= 0 or size.x <= 0.0 or size.y <= 0.0:
		return
	if _heights.size() != bar_count:
		_resize_buffers()

	match style:
		Style.BARS:
			_draw_bars()
		Style.MIRROR:
			_draw_mirror()
		Style.CIRCLE:
			_draw_circle()

func _draw_bars() -> void:
	var step := size.x / float(bar_count)
	var effective_gap := minf(maxf(gap, 0.0), step * 0.45)
	var bar_w := step - effective_gap
	var peak_h := minf(3.0, size.y)

	for i in bar_count:
		var x := float(i) * step + effective_gap * 0.5
		var h := _heights[i] * size.y
		if h > 0.5:
			draw_rect(Rect2(x, size.y - h, bar_w, h), _sample_bar_color(i, _heights[i]))
		var py := clampf(size.y - _peaks[i] * size.y - peak_h, 0.0, size.y - peak_h)
		draw_rect(Rect2(x, py, bar_w, peak_h), peak_color)

func _draw_mirror() -> void:
	var step := size.x / float(bar_count)
	var effective_gap := minf(maxf(gap, 0.0), step * 0.45)
	var bar_w := step - effective_gap
	var mid_y := size.y * 0.5
	var peak_h := minf(2.0, mid_y)

	for i in bar_count:
		var x := float(i) * step + effective_gap * 0.5
		var half_h := _heights[i] * mid_y
		if half_h > 0.5:
			draw_rect(
				Rect2(x, mid_y - half_h, bar_w, half_h * 2.0),
				_sample_bar_color(i, _heights[i])
			)
		var peak_off := clampf(_peaks[i] * mid_y, peak_h, mid_y)
		draw_rect(Rect2(x, mid_y - peak_off, bar_w, peak_h), peak_color)
		draw_rect(Rect2(x, mid_y + peak_off - peak_h, bar_w, peak_h), peak_color)

func _draw_circle() -> void:
	var center := size * 0.5
	var max_r := minf(size.x, size.y) * 0.5
	var inner_r := max_r * circle_inner_ratio
	var span_r := maxf(max_r - inner_r, 1.0)
	var arc_step := (TAU * inner_r) / float(bar_count)
	var line_w := maxf(arc_step - minf(maxf(gap, 0.0), arc_step * 0.45), 1.0)
	var peak_len := minf(3.0, span_r)

	for i in bar_count:
		var angle := (float(i) / float(bar_count)) * TAU - PI * 0.5
		var dir := Vector2(cos(angle), sin(angle))
		var r_end := inner_r + _heights[i] * span_r
		draw_line(
			center + dir * inner_r,
			center + dir * r_end,
			_sample_bar_color(i, _heights[i]),
			line_w
		)
		var p_start := inner_r + clampf(_peaks[i] * span_r - peak_len, 0.0, span_r - peak_len)
		draw_line(
			center + dir * p_start,
			center + dir * (p_start + peak_len),
			peak_color,
			line_w
		)

func set_bus(new_bus: StringName) -> void:
	bus_name = new_bus
	if not Engine.is_editor_hint():
		_resolve_spectrum()
		
