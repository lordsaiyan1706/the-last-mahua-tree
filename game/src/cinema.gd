extends Node2D
## A scene that plays by itself, timed in seconds to its music: camera moves, the storyteller's lines, cuts, and skipping.
## Opening (Chapter 1) and Story (the others) are such scenes.

var world: Node                          # the chapter it belongs to
var _away := false                       # the camera is on a set, far off the map
var _flash: ColorRect
var _shots: Array[Tween] = []            # camera moves of the present shot
var _look := Vector2.ZERO
var _zoom := 1.0
var _over := false
var _time := 0.0
const HOLD := 1.1                         # seconds a button, or the screen, is held to skip: nobody loses a scene by a slip
var _holding := false
var _held := 0.0


func _tween(what: Object, property: NodePath, to: Variant, seconds: float) -> Tween:
	var t := create_tween()
	t.tween_property(what, property, to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if what == self: _shots.append(t)
	return t


func _move(look: Vector2, zoom: float, seconds: float) -> void:
	_tween(self, ^"_look", look, seconds)
	_tween(self, ^"_zoom", zoom, seconds)


func _until(second: float) -> void:
	while _time < second and not _over: await get_tree().process_frame


## Hold everything still, and darken the page, before the first picture.
func _curtain_up(chapter: Node) -> void:
	world = chapter
	z_index = 1
	world.busy = true
	world.traveller.held = true
	world.page.may_pause = false
	world.page.dark.color.a = 1.0
	_flash = ColorRect.new()
	_flash.color = Color(1.0, 0.86, 0.58, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.page.add_child(_flash)
	world.page.move_child(_flash, 0)


## A wash of light (or dark) over the cut between two places.
func _wash(colour: Color, at: float) -> void:
	await _until(at - 0.7)
	if _over: return
	_flash.color = Color(colour, 0.0)
	var t := create_tween()
	t.tween_property(_flash, ^"color:a", 1.0, 0.68)
	t.tween_property(_flash, ^"color:a", 0.0, 1.5)
	await _until(at)


## A line of the story: written, and spoken by the storyteller a breath later.
func _tell(voice: String, words: String, seconds: float) -> void:
	world.page.say(words, seconds)
	Sound.make_way(0.7)
	await _until(_time + 0.45)
	if not _over: Sound.speak(StringName("voice_" + voice))


func _input(event: InputEvent) -> void:
	if _over or _time < 0.6: return
	var mouse: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	for a: StringName in [&"jump", &"interact", &"pause", &"ui_accept"]:
		if event.is_action_pressed(a) or mouse and event.is_pressed(): _holding = true
		elif event.is_action_released(a) or mouse: _holding = false
		else: continue
		get_viewport().set_input_as_handled()
		return


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: _holding = false


func _process(delta: float) -> void:
	if _over or world == null: return
	_held = minf(HOLD, _held + delta) if _holding else maxf(0.0, _held - delta * 3.0)
	world.page.skip_held(_held / HOLD, delta)
	if _held >= HOLD: _holding = false; _skip()


func _exit_tree() -> void: _over = true                   # the player has left: nothing of it goes on


func _skip() -> void:
	_over = true
	world.page.quiet()
	await world.page.fade(1.0, 0.35)
	Sound.hush()
	_title()
	_finish()
	world.settle_camera()
	world.page.fade(0.0, 0.9)


func _title() -> void: pass
func _finish() -> void: pass


## The chapter is the player's from here.
func _hand_over() -> void:
	_over = true
	world.air = {}
	Sound.music_away(2.6)
	_flash.queue_free()
	world.focus = Vector2.INF
	Engine.time_scale = Chapter.TEMPO
	world.busy = false
	world.traveller.held = false
	world.page.may_pause = true
	world.page.bars(false)
	world.page.skip_gone()
	world._title_up = true
	world.director = null
	world._save(true)
	queue_free()
