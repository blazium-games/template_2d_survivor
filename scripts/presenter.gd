extends Node2D

const Rules = preload("res://scripts/rules.gd")
const PUFF := preload("res://assets/pixelboy_ninja_adventure/fx/smoke_puff.png")
const ARC := preload("res://assets/pixelboy_ninja_adventure/fx/slash_arc.png")
const TUNE := preload("res://assets/pixelboy_ninja_adventure/music/fight_loop.ogg")
const STRIDE := 160.0
const DRIFT := 40.0
const HUDDLE := 30.0
const MISS_TINT := Color("#FF6B6B")
var rules = Rules.new()
var leaving := false
var stride_clock := 0.0
var jolt := 0.0

@onready var mover: ColorRect = $Mover
@onready var foe: ColorRect = $Foe
@onready var region: ColorRect = $SpawnRegion
@onready var hud: CanvasLayer = $Hud
@onready var lens: Camera2D = $SheetLens
@onready var reach_ring: Line2D = $Mover/Reach

func _ready() -> void:
	lens.make_current()
	_trace_reach()
	hud.show_xp(rules.xp, Rules.NEED)
	_keep_tune()

func _process(_delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	mover.position += wish * STRIDE * _delta
	mover.position = mover.position.clamp(region.position, region.position + region.size - mover.size)
	var was := foe.position
	# The foe stops a short gap away so both sprites stay readable.
	if foe.position.distance_to(mover.position) > HUDDLE:
		foe.position = foe.position.move_toward(mover.position, DRIFT * _delta)
	stride_clock += _delta
	_pose($Mover/Look, wish, 9.0)
	_pose($Foe/Look, foe.position - was, 5.0)
	_glow_reach()
	_settle_lens(_delta)
	if Input.is_action_just_pressed("primary") and not leaving:
		_swing()

# One primary press: the rules decide, the scene only shows the outcome.
func _swing() -> void:
	var gap := mover.position.distance_to(foe.position)
	if not rules.in_reach(gap):
		_whiff()
	elif not rules.admit():
		$MissSound.play()
		hud.say("Cap reached: no more foes this run", MISS_TINT)
	else:
		rules.grant_xp(1)
		_land_hit()
	if rules.may_pick():
		_level_up()

func _land_hit() -> void:
	var foe_mid := foe.position + foe.size * 0.5
	_slash_toward(foe_mid, 1.0)
	_puff_at(foe_mid)
	_squash($Foe/Look)
	jolt = 5.0
	$HitSound.play()
	$GemSound.play()
	hud.say("Hit! +1 XP", Color("#D78BF2"))
	hud.fly_gem(get_viewport().get_canvas_transform() * foe_mid, rules.xp, Rules.NEED)

# The reject: out of reach, so no XP. Flash the ring and say why.
func _whiff() -> void:
	_slash_toward(foe.position + foe.size * 0.5, 0.45)
	$MissSound.play()
	hud.say("Out of reach: get within %d px of the foe" % int(Rules.REACH), MISS_TINT)
	var blink := create_tween()
	reach_ring.default_color = MISS_TINT
	blink.tween_property(reach_ring, "width", 4.0, 0.08)
	blink.tween_property(reach_ring, "width", 1.5, 0.25)

func _level_up() -> void:
	leaving = true
	hud.say("Level up! Pick an upgrade", Color("#FFD25A"))
	get_tree().create_timer(0.35).timeout.connect(_go.bind("res://scenes/pick.tscn"))

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)

# Picks a frame from a 4-column sheet (down, up, left, right) and walks rows.
func _pose(look: Sprite2D, motion: Vector2, pace: float) -> void:
	var side := look.frame % 4
	var row := 0
	if motion.length() > 0.01:
		if absf(motion.x) > absf(motion.y):
			side = 3 if motion.x > 0.0 else 2
		else:
			side = 0 if motion.y > 0.0 else 1
		row = int(stride_clock * pace) % 4
	look.frame = row * 4 + side

func _trace_reach() -> void:
	var dots := PackedVector2Array()
	for i in 49:
		dots.append(Vector2.from_angle(TAU * i / 48.0) * Rules.REACH)
	reach_ring.points = dots

func _glow_reach() -> void:
	var close := rules.in_reach(mover.position.distance_to(foe.position))
	var want := Color(0.68, 0.25, 0.87, 0.9) if close else Color(1, 1, 1, 0.28)
	reach_ring.default_color = reach_ring.default_color.lerp(want, 0.15)

func _slash_toward(spot: Vector2, strength: float) -> void:
	var arc := Sprite2D.new()
	arc.texture = ARC
	arc.hframes = 6
	arc.z_index = 2
	var mid := mover.position + mover.size * 0.5
	var aim := (spot - mid).normalized()
	arc.position = mid + aim * 18.0
	arc.rotation = aim.angle() - PI * 0.5
	arc.modulate.a = strength
	add_child(arc)
	var sweep := create_tween()
	sweep.tween_property(arc, "frame", 5, 0.22)
	sweep.tween_callback(arc.queue_free)

func _puff_at(spot: Vector2) -> void:
	var puff := Sprite2D.new()
	puff.texture = PUFF
	puff.hframes = 6
	puff.position = spot
	puff.z_index = 2
	puff.scale = Vector2(0.9, 0.9)
	add_child(puff)
	var fade := create_tween()
	fade.tween_property(puff, "frame", 5, 0.35)
	fade.tween_callback(puff.queue_free)

func _squash(look: Sprite2D) -> void:
	var rest := look.scale
	var hit := create_tween()
	look.modulate = Color(2.2, 2.2, 2.2)
	hit.tween_property(look, "scale", rest * Vector2(1.35, 0.7), 0.06)
	hit.tween_property(look, "scale", rest, 0.14).set_trans(Tween.TRANS_BACK)
	hit.parallel().tween_property(look, "modulate", Color.WHITE, 0.18)

# Gentle screen shake that decays on its own.
func _settle_lens(delta: float) -> void:
	jolt = move_toward(jolt, 0.0, 30.0 * delta)
	lens.offset = Vector2(randf_range(-jolt, jolt), randf_range(-jolt, jolt))

# Soft music loop that survives scene changes (one player on the root).
func _keep_tune() -> void:
	var root := get_tree().root
	if root.has_node("Tune"):
		return
	var tune := AudioStreamPlayer.new()
	tune.name = "Tune"
	tune.stream = TUNE
	tune.volume_db = -22.0
	tune.autoplay = true
	root.add_child.call_deferred(tune)
