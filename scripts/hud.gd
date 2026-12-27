extends CanvasLayer

# Survivor HUD, built in code so the opener scene stays small.
# Hub colours: a dark top bar with an accent rule, the XP meter, a notice
# line for every rule outcome, the pause veil, and a "Made with Blazium" line.

const BASE := Color("#231C37")
const ACCENT := Color("#AD41DE")
const SOFT := Color("#EDE6F7")
const GEM := preload("res://assets/pixelboy_ninja_adventure/sprites/gem_purple.png")

var meter: ProgressBar
var meter_text: Label
var notice: Label
var veil: Control
var notice_fade: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_top()
	_build_notice()
	_build_footer()
	_build_veil()

func _process(_delta: float) -> void:
	veil.visible = BootGuard.halted

# Sets the meter to xp / need with a short slide.
func show_xp(xp: int, need: int) -> void:
	meter.max_value = need
	create_tween().tween_property(meter, "value", float(mini(xp, need)), 0.18)
	meter_text.text = "XP %d / %d" % [xp, need]

# Shows one rule outcome for a moment, then fades it.
func say(text: String, tint: Color = SOFT) -> void:
	notice.text = text
	notice.modulate = tint
	if notice_fade:
		notice_fade.kill()
	notice_fade = create_tween()
	notice_fade.tween_interval(1.1)
	notice_fade.tween_property(notice, "modulate:a", 0.0, 0.4)

# Flies a gem from a screen point into the meter, then updates it.
func fly_gem(from: Vector2, xp: int, need: int) -> void:
	var gem := Sprite2D.new()
	gem.texture = GEM
	gem.scale = Vector2(2.5, 2.5)
	gem.position = from
	add_child(gem)
	var goal := meter.global_position + Vector2(meter.size.x * float(xp) / need, meter.size.y * 0.5)
	var trip := create_tween()
	trip.tween_property(gem, "position", from + Vector2(0, -40), 0.12).set_ease(Tween.EASE_OUT)
	trip.tween_property(gem, "position", goal, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	trip.parallel().tween_property(gem, "scale", Vector2(1.4, 1.4), 0.32)
	trip.tween_callback(gem.queue_free)
	trip.tween_callback(show_xp.bind(xp, need))
	trip.tween_callback(_bump_meter)

func _bump_meter() -> void:
	var bump := create_tween()
	bump.tween_property(meter, "scale", Vector2(1.06, 1.25), 0.06)
	bump.tween_property(meter, "scale", Vector2.ONE, 0.12)

func _build_top() -> void:
	var bar := Panel.new()
	bar.add_theme_stylebox_override("panel", _box(BASE, ACCENT, 0, 4, 0))
	bar.position = Vector2.ZERO
	bar.size = Vector2(1280, 60)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	bar.add_child(_text("SURVIVOR", 48, Vector2(24, 0), SOFT))
	meter = ProgressBar.new()
	meter.show_percentage = false
	meter.position = Vector2(440, 18)
	meter.size = Vector2(400, 22)
	meter.pivot_offset = meter.size * 0.5
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.add_theme_stylebox_override("background", _box(Color("#140F22"), Color("#4A3A6B"), 2, 0))
	meter.add_theme_stylebox_override("fill", _box(ACCENT, Color("#D78BF2"), 0, 0, 2))
	bar.add_child(meter)
	meter_text = _text("XP 0 / 5", 32, Vector2(860, 8), SOFT)
	bar.add_child(meter_text)

func _build_notice() -> void:
	notice = _text("", 32, Vector2(0, 74), SOFT)
	notice.size = Vector2(1280, 40)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_color_override("font_outline_color", BASE)
	notice.add_theme_constant_override("outline_size", 8)
	add_child(notice)

func _build_footer() -> void:
	var keys := _text("WASD move   F / click strike   Esc pause", 32, Vector2(24, 676), SOFT)
	keys.add_theme_color_override("font_outline_color", BASE)
	keys.add_theme_constant_override("outline_size", 8)
	add_child(keys)
	var made := _text("Made with Blazium", 32, Vector2(1020, 676), Color("#D78BF2"))
	made.add_theme_color_override("font_outline_color", BASE)
	made.add_theme_constant_override("outline_size", 8)
	add_child(made)

func _build_veil() -> void:
	veil = ColorRect.new()
	veil.color = Color(BASE, 0.78)
	veil.size = Vector2(1280, 720)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.visible = false
	add_child(veil)
	var head := _text("Paused", 80, Vector2(0, 260), SOFT)
	head.size.x = 1280
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	veil.add_child(head)
	var tip := _text("Esc to resume", 32, Vector2(0, 360), Color("#D78BF2"))
	tip.size.x = 1280
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	veil.add_child(tip)

func _text(words: String, px: int, at: Vector2, tint: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", preload("res://assets/font_m5x7/m5x7.ttf"))
	label.text = words
	label.position = at
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", px)
	label.add_theme_color_override("font_color", tint)
	return label

func _box(fill: Color, edge: Color, all_edges: int, low_edge: int, corner: int = 3) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(all_edges)
	if low_edge > 0:
		box.border_width_bottom = low_edge
	box.set_corner_radius_all(corner)
	return box
