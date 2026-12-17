extends Node

# Scripted demo for docs/media. Run it with:
#   blazium --path . res://tools/capture/capture.tscn
# It moves itself to the root, opens the real opener, and plays one loop:
# wall clamp, an out-of-reach primary (rejected), five in-reach primaries,
# the pick scene, and the click that returns to the opener.
# It prints DEMO lines and a final DEMO RESULT. In the editor it does nothing.
# Set DEMO_NO_CAPTIONS=1 to hide the captions and the HUD (clean header frames).

const OPENER := "res://scenes/opener.tscn"
const PICK := "res://scenes/pick.tscn"

var clock := 0.0
var beat := 0
var wait_until := 0.0
var presses := 0
var let_go_at := -1.0
var faults: PackedStringArray = []
var caption: Label
var bare := OS.get_environment("DEMO_NO_CAPTIONS") == "1"

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	caption = Label.new()
	caption.position = Vector2(24, 620)
	caption.add_theme_font_size_override("font_size", 32)
	caption.add_theme_color_override("font_outline_color", Color.BLACK)
	caption.add_theme_constant_override("outline_size", 8)
	caption.visible = not bare
	layer.add_child(caption)
	_hop_to_root.call_deferred()

func _hop_to_root() -> void:
	var tree := get_tree()
	get_parent().remove_child(self)
	tree.root.add_child(self)
	tree.change_scene_to_file(OPENER)

func _process(delta: float) -> void:
	clock += delta
	if let_go_at >= 0.0 and clock >= let_go_at:
		Input.action_release("primary")
		let_go_at = -1.0
	if clock < wait_until:
		return
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path in [OPENER, PICK]:
		return
	if bare and scene.has_node("Hud"):
		scene.get_node("Hud").visible = false
	match beat:
		0:
			_say("Survivor: WASD moves inside the spawn region")
			Input.action_press("stride_west")
			_next_beat(1.6)
		1:
			Input.action_release("stride_west")
			var left: float = scene.get_node("SpawnRegion").position.x
			_check(scene.mover.position.x >= left, "mover stays inside the region (x=%.0f)" % scene.mover.position.x)
			_say("Too far: primary is rejected, XP stays 0")
			_tap_primary()
			_next_beat(1.4)
		2:
			_check(scene.rules.xp == 0, "far primary rejected (xp=%d)" % scene.rules.xp)
			_say("Close the gap to the foe")
			Input.action_press("stride_east")
			_next_beat(0.1)
		3:
			if scene.mover.position.distance_to(scene.foe.position) < 40.0:
				Input.action_release("stride_east")
				_next_beat(0.4)
		4:
			if scene.scene_file_path == PICK:
				_check(presses == 5, "pick opened after %d in-reach primaries" % presses)
				_say("Upgrade ready: click the card to take it")
				_next_beat(1.8)
				beat = 5
			else:
				presses += 1
				_say("In reach: primary admits a foe, XP %d / 5" % (scene.rules.xp + 1))
				_tap_primary()
				_next_beat(0.6)
				beat = 4
		5:
			_click_world(scene, scene.get_node("PickCard").get_global_rect().get_center())
			_next_beat(0.6)
		6:
			if not _check(scene.scene_file_path == OPENER, "card click returned to the opener"):
				beat = 10
				return
			_check(scene.rules.xp == 0, "new run starts at xp 0")
			_say("Back in the spawn region for the next run")
			_next_beat(2.0)
		7:
			_say("Esc pauses: the mover holds still while halted")
			_tap_halt()
			_next_beat(0.3)
		8:
			Input.action_press("stride_north")
			_next_beat(1.0)
		9:
			Input.action_release("stride_north")
			_check(BootGuard.halted, "Esc halted the tree")
			_check(is_equal_approx(scene.mover.position.y, 190.0), "halt freezes the mover (y=%.1f)" % scene.mover.position.y)
			_tap_halt()
			_say("Survivor starter")
			_next_beat(1.5)
		10:
			var verdict := "ok" if faults.is_empty() else "fail: " + ", ".join(faults)
			print("DEMO RESULT %s" % verdict)
			beat = 99
			get_tree().quit(0 if faults.is_empty() else 1)

func _next_beat(hold: float) -> void:
	wait_until = clock + hold
	beat += 1

func _tap_primary() -> void:
	Input.action_press("primary")
	let_go_at = clock + 0.1

func _tap_halt() -> void:
	var ev := InputEventAction.new()
	ev.action = "halt"
	ev.pressed = true
	Input.parse_input_event(ev)

func _click_world(scene: Node, spot: Vector2) -> void:
	var screen: Vector2 = scene.get_viewport().get_canvas_transform() * spot
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = screen
		ev.global_position = screen
		Input.parse_input_event(ev)

func _say(text: String) -> void:
	caption.text = text
	print("DEMO %s" % text)

func _check(ok: bool, what: String) -> bool:
	print("DEMO %s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		faults.append(what)
	return ok
