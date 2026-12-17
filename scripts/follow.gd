extends Node2D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()
var taken := false

func _ready() -> void:
	$SheetLens.make_current()
	if rules.in_reach(12.0):
		rules.grant_xp(5)
	$JingleSound.play()
	_present_card()

func _process(_delta: float) -> void:
	$PickCard/Icon.position.y = 34.0 + sin(Time.get_ticks_msec() / 260.0) * 2.0

func _unhandled_input(event: InputEvent) -> void:
	if taken:
		return
	if event.is_action_pressed("primary") and rules.may_pick():
		taken = true
		rules.try_upgrade()
		_take_card()

# Pop the card in so the level-up reads as a moment, not a cut.
func _present_card() -> void:
	var card: Control = $PickCard
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.6, 0.6)
	var pop := create_tween()
	pop.tween_property(card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Confirm sound and a short fade, then a fresh run in the opener.
func _take_card() -> void:
	var card: Control = $PickCard
	$TakeSound.play()
	var fade := create_tween()
	fade.tween_property(card, "scale", Vector2(1.1, 1.1), 0.1)
	fade.tween_property(card, "modulate:a", 0.0, 0.2)
	fade.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/opener.tscn"))
