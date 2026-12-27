class_name Chapter
extends ForestWorld
## What every chapter does: lights that remember her place, gathering, hints, touching, story moments, falling, the menu, saving.
## A chapter extends this, fills in [member key] and [member pieces], calls [method begin], and overrides what it needs.

const TOUCH := 125.0
@onready var page: Page = $Page
var key := ""                            # its name in the save
var version := 1                         # saves from another version start over
var land: Array = []
var light_index := -1                    # the last crook she woke; -1 is the beginning
var gathered := {}                       # names of flowers and feathers she has taken
var busy := false                        # a story moment or a fall is playing
var finished := false
var _start: Vector2
var _saves := false
var _crooks: Array[Dictionary] = []
var _title_up := false
var _run_of := 0
var _last_chime := -10000


# ------------------------------------------------------------------ for a chapter to override

func _touchable() -> StringName: return &""              ## what her hand would find here
func _touch(_what: StringName) -> void: pass
func _state() -> Dictionary: return {}                   ## what to save beyond the usual
func _restore(_from: Dictionary) -> void: pass
func _woke(_light: int) -> void: pass
func _lost() -> bool: return false                       ## has she fallen out of the world?
func _calm_down() -> void: pass                          ## put dangers back, while the screen is dark
func _own_hint() -> StringName: return &""


# ------------------------------------------------------------------ beginning

func read_land(pieces: String) -> void: land = (load(pieces) as JSON).data.land


func begin(title: String, small: String) -> void:
	_start = traveller.position
	open_world()
	for c: Node2D in $Lights.get_children(): _crooks.append({node = c, lamp = add_lamp(c.position + Vector2(39 * 0.8, -168 * 0.8), c.position.y, 0.0)})
	for v: Area2D in $Vines.get_children():
		v.body_entered.connect(func(b: Node2D) -> void: if b == traveller: traveller.climbable = v)
		v.body_exited.connect(func(b: Node2D) -> void: if b == traveller and traveller.climbable == v: traveller.climbable = null)
	traveller.reached.connect(func() -> void: if not busy: _touch(_touchable()))
	page.begin_again.connect(_begin_again)
	page.return_to_light.connect(_fallen)
	_saves = get_tree().current_scene == self and OS.get_cmdline_user_args().is_empty()
	if _saves: _load()
	_arguments()
	settle_camera()
	_follow_air()
	_title_up = light_index < 0 and OS.get_cmdline_user_args().is_empty() and not Journey.play_opening
	if _title_up: page.title(title, small)
	if not Journey.play_opening: page.fade(0.0, 1.6)


func on_land(x: float) -> float:
	for line: Array in land:
		if x < line[0][0] or x > line[-1][0]: continue
		for i in line.size() - 1:
			if line[i + 1][0] >= x: return remap(x, line[i][0], line[i + 1][0], line[i][1], line[i + 1][1]) if line[i + 1][0] > line[i][0] else line[i][1]
	return 1000.0


## For stills and tests: --x= --y= --camera=x,y --zoom= --light= --demo= --shot=file, and what a chapter adds
func _arguments() -> void:
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--x": traveller.place(Vector2(value.to_float(), on_land(value.to_float()) - 2.0))
			"--y": traveller.place(Vector2(traveller.position.x, value.to_float()))
			"--zoom": player_zoom = value.to_float()
			"--light": light_index = value.to_int()
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); still = true
			"--demo":
				var demo: Node = (load("res://src/demo.gd") as GDScript).new()
				demo.set(&"plan", demo.get(&"CHAPTER")[StringName(value)])
				add_child(demo)
			"--shot": page.dark.color.a = 0.0; screenshot(value)
			_: _argument(arg)


func _argument(_arg: String) -> void: pass


## Call every frame, before the chapter's own work.
func every_frame(delta: float) -> void:
	player_zoom = clampf(player_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.8, 2.0)
	if _title_up and absf(traveller.position.x - _start.x) > 170.0:
		_title_up = false
		page.clear_title()
	_gather()
	_hints()
	for i in _crooks.size():
		var c := _crooks[i]
		if not busy and i > light_index and traveller.is_on_floor() and absf(traveller.position.x - c.node.position.x) < 80.0 and absf(traveller.position.y - c.node.position.y) < 80.0:
			light_index = i
			Sound.play(&"lamp", 0.6)
			_woke(i)
			_save()
		var goal := 1.0 if i <= light_index else 0.0
		c.lamp.power = move_toward(c.lamp.power, goal * (0.94 + 0.06 * sin(Time.get_ticks_msec() * 0.003 + i)), delta * 1.4)
		(c.node.get_node(^"Awake") as Sprite2D).modulate.a = c.lamp.power
	if not busy and _lost(): _fallen()


func finish_frame(delta: float) -> void:
	move_camera(delta)
	_follow_air()
	update_air()


func _follow_air() -> void:
	$Pollen.position = camera.position
	$FallingLeaves.position = camera.position + Vector2(200, -420)


# ------------------------------------------------------------------ gathering and hints

func _gather() -> void:
	var heart := traveller.position + Vector2(0, -105)
	for kind: Node in [$Flowers, $Feathers]:
		for f: Sprite2D in kind.get_children():
			var name_of := kind.name + "/" + f.name
			if gathered.has(name_of): continue
			if not f.has_meta(&"home"): f.set_meta(&"home", f.position.y)
			f.position.y = float(f.get_meta(&"home")) + 7.0 * sin(Time.get_ticks_msec() * 0.0021 + f.position.x)
			f.rotation = 0.08 * sin(Time.get_ticks_msec() * 0.0013 + f.position.x)
			var middle_of := f.position + Vector2(0, 37)
			if absf(middle_of.x - heart.x) > (90.0 if traveller.swimming else 62.0) or absf(middle_of.y - heart.y) > 125.0: continue
			gathered[name_of] = true
			if kind == $Flowers: _chime()
			else: Sound.play(&"feather", 0.7)
			var t := f.create_tween().set_parallel()
			t.tween_property(f, ^"position", heart + Vector2(-20, -40), 0.35).set_ease(Tween.EASE_IN)
			t.tween_property(f, ^"scale", f.scale * 0.35, 0.35)
			t.chain().tween_property(f, ^"modulate:a", 0.0, 0.12)
			page.gathered(count("Flowers"), $Flowers.get_child_count(), count("Feathers"), $Feathers.get_child_count())


## Flowers taken in quick succession climb a scale.
func _chime() -> void:
	var now := Time.get_ticks_msec()
	_run_of = _run_of + 1 if now - _last_chime < 2600 else 0
	_last_chime = now
	Sound.play(&"flower", 0.5, pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16][mini(_run_of, 7)] / 12.0) * 0.8)


func count(kind: String) -> int:
	return gathered.keys().filter(func(k: String) -> bool: return k.begins_with(kind)).size()


func _hints() -> void:
	page.hint = &""
	if busy: return
	if _touchable() != &"":
		if traveller.interacting <= 0.0: page.hint = &"touch"
		return
	var own := _own_hint()
	if own != &"": page.hint = own; return
	for h: Marker2D in $Hints.get_children():
		if h.get_meta(&"text") == &"glide" and not traveller.scarf_awake: continue
		if absf(h.position.x - traveller.position.x) < float(h.get_meta(&"reach")) and absf(h.position.y - traveller.position.y) < 170.0 and not traveller.climbing: page.hint = h.get_meta(&"text")


# ------------------------------------------------------------------ story moments

func near(at: Vector2, wide := TOUCH, high := 60.0) -> bool:
	return absf(traveller.position.x - at.x) < wide and absf(traveller.position.y - at.y) < high


func _moment(look: Vector2, zoom: float) -> void:
	busy = true
	traveller.held = true
	focus = look
	focus_zoom = zoom


func _moment_over() -> void:
	focus = Vector2.INF
	traveller.held = false
	busy = false
	_save()


func wait(seconds: float) -> void: await get_tree().create_timer(seconds, false, true).timeout


## The card at the end of a chapter, then on to the next one (or back to the title).
func _the_end(big: String, small: String, next: String) -> void:
	_save()
	page.title(big, small)
	await wait(4.5)
	page.clear_title()
	if not _saves: return _moment_over()                  # tests and films stay here
	await page.fade(1.0, 1.6)
	if next == "": Journey.title()
	else: Journey.go(next)


# ------------------------------------------------------------------ falling, saving

func _fallen(taken := false) -> void:
	if busy: return
	busy = true
	traveller.held = true
	if taken: Sound.play(&"caught", 0.9)
	await page.fade(1.0, 0.5 if taken else 0.28)
	_calm_down()
	traveller.place(_start if light_index < 0 else (_crooks[light_index].node as Node2D).position + Vector2(-10, -8))
	settle_camera()
	await wait(0.15)
	traveller.held = false
	busy = false
	page.fade(0.0, 0.45)


func _save() -> void:
	if not _saves: return
	var all := {version = version, light = light_index, gathered = gathered.keys(), finished = finished}
	all.merge(_state())
	Journey.write(key, all)


func _load() -> void:
	var from := Journey.read(key)
	if from.get("version", 0) != version: return
	light_index = clampi(from.get("light", -1), -1, _crooks.size() - 1)
	for k: String in from.get("gathered", []):
		var n := get_node_or_null(NodePath(k)) as Sprite2D
		if n != null: gathered[k] = true; n.hide()
	finished = from.get("finished", false)
	_restore(from)
	if light_index >= 0: traveller.place((_crooks[light_index].node as Node2D).position + Vector2(-10, -8))


func _begin_again() -> void:
	if _saves: Journey.write(key, {})
	Journey.play_opening = false
	get_tree().paused = false
	get_tree().reload_current_scene()
