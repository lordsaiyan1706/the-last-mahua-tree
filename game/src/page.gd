class_name Page
extends CanvasLayer
## Words on screen: title, gentle key hints, what she has gathered, the pause menu, and fading to dark.

signal begin_again
signal return_to_light
signal leave

const Line := preload("res://src/hint_line.gd")
const CREAM := Color(0.98, 0.90, 0.74)
const WORDS := {   # keyboard, gamepad
	&"move": ["[A] [D]   to walk          [Space]   to jump", "[Stick]   to walk          [A]   to jump"], &"jump": ["Hold [Space] longer to jump higher", "Hold [A] longer to jump higher"],
	&"climb": ["Hold [W] to climb", "Hold [Up] to climb"], &"push": ["Hold [L], then [A] [D]   to push or pull", "Hold [RT] and lean the [Stick]   to push or pull"],
	&"glide": ["Hold [Space] in the air to open your scarf", "Hold [A] in the air to open your scarf"], &"run": ["Run!", "Run!"],
	&"swim": ["[A]  [D]  [W]  [S]   to swim          [Space]   to kick, or leap out", "[Stick]   to swim          [A]   to kick, or leap out"], &"air": ["You need air", "You need air"], &"ride": ["Jump the branches!", "Jump the branches!"], &"log": ["Jump to the next log!", "Jump to the next log!"],
	&"strike": ["[J]   or [left mouse]   to strike", "[B]   to strike"], &"behind": ["Its bark is in front: rush through it with [K], then strike", "Its bark is in front: rush through it with [RB], then strike"], &"heart": ["Its heart is open!", "Its heart is open!"],
	&"bend": ["Hold [W] at the bamboo. Let it bow, then [Space]", "Hold [Up] at the bamboo. Let it bow, then [A]"], &"swing": ["Jump to the vine. Lean to swing, [Space] to let go", "Jump to the vine. Lean to swing, [A] to let go"], &"double": ["[Space], and [Space] again in the air", "[A], and [A] again in the air"], &"mount": ["[E]   to climb on", "[X]   to climb on"], &"gallop": ["[Space] to leap     [J] to strike     [K] to rush", "[A] to leap     [B] to strike     [RB] to rush"], &"tired": ["It is down! Strike!", "It is down! Strike!"], &"dive": ["Leap over it, or strike as it comes", "Leap over it, or strike as it comes"],
	&"hold": ["Hold on! The deer will leap", "Hold on! The deer will leap"],
	&"beam": ["The lotus is asleep. What does a flower wake to?", "The lotus is asleep. What does a flower wake to?"], &"stream": ["[E]   to turn the water", "[X]   to turn the water"], &"aboard": ["Step onto the flower", "Step onto the flower"], &"lean": ["Lean left and right to steer", "Lean left and right to steer"],
	&"shy": ["It is shy. Hold [Shift] to go softly", "It is shy. Go softly: tilt the stick only a little"], &"room": ["Give it room. It will look out again", "Give it room. It will look out again"],
	&"still": ["Be still", "Be still"], &"fireflies": ["Fireflies will stay with you, for a while", "Fireflies will stay with you, for a while"], &"lit": ["Some things are only there while light touches them", "Some things are only there while light touches them"], &"moon": ["The wind takes your fireflies. Go with the moonlight", "The wind takes your fireflies. Go with the moonlight"], &"send": ["[B]   to send your light ahead", "[Y]   to send your light ahead"], &"follow_deer": ["Run. The light will hold you", "Run. The light will hold you"],
	&"lung": ["The roots breathe. Open your scarf when they do", "The roots breathe. Open your scarf when they do"], &"weigh": ["One goes down, the other goes up", "One goes down, the other goes up"], &"asleep": ["It sleeps. Something is still missing", "It sleeps. Something is still missing"], &"climb_out": ["Climb!", "Climb!"],
	&"dark": ["It is in the memory too", "It is in the memory too"], &"remember": ["[B]   to remember", "[Y]   to remember"], &"steps_then": ["There were steps here once", "There were steps here once"], &"half_then": ["Some of the way was then. Some of it is now", "Some of the way was then. Some of it is now"], &"hoist": ["Where she lets it go, there it hangs", "Where she lets it go, there it hangs"],
	&"dry": ["This was full of water once", "This was full of water once"], &"sapling": ["A tree could have grown here", "A tree could have grown here"], &"stuck": ["Roots hold it now. They did not always", "Roots hold it now. They did not always"], &"hide": ["Stand behind something when its light comes", "Stand behind something when its light comes"], &"corner": ["There is one more piece of the wall", "There is one more piece of the wall"], &"kept_lamp": ["Somebody kept this lamp once", "Somebody kept this lamp once"], &"heavy": ["Too heavy for her. Not for everything", "Too heavy for her. Not for everything"],
	&"one_water": ["There is only one water. Call it where you need it", "There is only one water. Call it where you need it"], &"dry_pool": ["The water is elsewhere. The vine leads back to the wheel", "The water is elsewhere. The vine leads back to the wheel"], &"on_leaf": ["Climb on the leaf: from there you can leap higher", "Climb on the leaf: from there you can leap higher"], &"ferry": ["Push the stone onto the leaf, step on, and push again: both will glide", "Push the stone onto the leaf, step on, and push again: both will glide"],
	&"empty_it": ["While the pool is empty, push the stone onto the leaf. Then call the water", "While the pool is empty, push the stone onto the leaf. Then call the water"], &"taller": ["Take the stone across on the leaf, and climb on top of it", "Take the stone across on the leaf, and climb on top of it"], &"to_sun": ["Swim against the closed flower: it needs the sunlight", "Swim against the closed flower: it needs the sunlight"],
	&"leave_light": ["[B]   to send your light. The flower will keep it", "[Y]   to send your light. The flower will keep it"], &"call_light": ["[B]   to call it back, from wherever it is", "[Y]   to call it back, from wherever it is"], &"in_dark": ["Some boughs hide from the light", "Some boughs hide from the light"], &"moon_cart": ["The flower wants the moon", "The flower wants the moon"],
	&"hold_gate": ["Any light will hold the gate open. Even yours", "Any light will hold the gate open. Even yours"], &"turn_flower": ["Where should the moonlight go?", "Where should the moonlight go?"], &"shadow": ["What stands in the light has a shadow behind it", "What stands in the light has a shadow behind it"], &"send_up": ["Hold [W] and press [B], to send it high", "Hold [Up] and press [Y], to send it high"],
	&"one_jar": ["There was only water enough for one of them", "There was only water enough for one of them"], &"wood": ["This tree would not be in the way, had it never grown", "This tree would not be in the way, had it never grown"], &"again": ["The gate is open. The tree could stand here again", "The gate is open. The tree could stand here again"],
	&"kept": ["Time does not touch this stone", "Time does not touch this stone"], &"leave": ["What you leave here was here then", "What you leave here was here then"], &"deep": ["How high did the water stand?", "How high did the water stand?"], &"wheel": ["It is broken now. It turned, then", "It is broken now. It turned, then"], &"higher": ["The water stood higher, after that", "The water stood higher, after that"], &"last_jar": ["The last of the water is yours to give", "The last of the water is yours to give"],
	&"old_lamp": ["An old lamp. Its lid is shut", "An old lamp. Its lid is shut"], &"on_the_root": ["Roll the open lamp onto the root, and step on with it", "Roll the open lamp onto the root, and step on with it"], &"with_the_light": ["The bridge is only there where the light is. Stay with it", "The bridge is only there where the light is. Stay with it"], &"shut_lid": ["These thorns love the light. [E] at the lamp shuts its lid", "These thorns love the light. [X] at the lamp shuts its lid"], &"shut_above": ["Shut the lid up here, and roll it through before the root sinks", "Shut the lid up here, and roll it through before the root sinks"], &"let_it_float": ["Let it float, and go along with its light", "Let it float, and go along with its light"], &"hurry": ["Shut the lid, and hurry: the bridge holds for a few breaths", "Shut the lid, and hurry: the bridge holds for a few breaths"],
	&"screen": ["The screen can be turned. Where should the wind go?", "The screen can be turned. Where should the wind go?"], &"wind_up": ["Leap into the rising wind and hold [Space]", "Leap into the rising wind and hold [A]"], &"wind_along": ["Leap out, and hold [Space]: the wind will carry you", "Leap out, and hold [A]: the wind will carry you"], &"thrown": ["When the wind lets go, the canes spring up. Stay on them", "When the wind lets go, the canes spring up. Stay on them"], &"wheel_first": ["The wheel holds a gate open, far over there", "The wheel holds a gate open, far over there"], &"then_fly": ["Turn the wind again, and fly before the gate closes", "Turn the wind again, and fly before the gate closes"], &"wave": ["Run with the wind, from cane to cane", "Run with the wind, from cane to cane"],
	&"checkpoint": ["Checkpoint!     If you fall, you come back to this flower", "Checkpoint!     If you fall, you come back to this flower"],
	&"skip": ["Hold [Space] to skip", "Hold [A] to skip", "Hold the screen to skip"],
	&"no_light": ["It is awake. But it has no light of its own", "It is awake. But it has no light of its own"], &"seed_up": ["What its light opens stays open only while it is near", "What its light opens stays open only while it is near"], &"seed_down": ["It is up there now, and its light with it", "It is up there now, and its light with it"], &"knot": ["This root was thin once", "This root was thin once"],
	&"look": ["[E]   Look closer", "[X]   Look closer"],
	&"go_back": ["The stone behind you is still asleep", "The stone behind you is still asleep"],
	&"swoop": ["[S]   to dive, then let go", "[Down]   to dive, then let go"],
	&"touch": ["[E]   to touch", "[X]   to touch"], &"hold_it": ["Hold  [E]", "Hold  [X]"],
}
## With thumbs nothing is written over the forest: the button itself is lit, and beside it stands what it does (touch.gd). First what is still said below, without a button; then the buttons.
const THUMBS := {
	&"move": ["Lean your left thumb to walk", {"A": "jump"}], &"jump": ["", {"A": "hold: higher"}], &"climb": ["Lean up to climb", {}], &"glide": ["", {"A": "hold in the air"}], &"swoop": ["Lean down to dive, then let go", {}],
	&"push": ["Lean to push or pull", {"RT": "hold"}], &"swim": ["Lean your left thumb to swim", {"A": "kick"}], &"strike": ["", {"B": "strike"}], &"behind": ["Its bark is in front", {"RB": "rush through", "B": "then strike"}],
	&"bend": ["Lean up at the bamboo, and let it bow", {"A": "then let go"}], &"swing": ["Lean to swing", {"A": "let go"}], &"double": ["", {"A": "again in the air"}], &"mount": ["", {"X": "climb on"}],
	&"gallop": ["", {"A": "leap", "B": "strike", "RB": "rush"}], &"stream": ["", {"X": "turn the water"}], &"send": ["", {"Y": "send your light"}], &"remember": ["", {"Y": "remember"}],
	&"leave_light": ["The flower will keep your light", {"Y": "leave it"}], &"call_light": ["", {"Y": "call it back"}], &"send_up": ["Lean up, to send it high", {"Y": "send"}], &"shut_lid": ["These thorns love the light", {"X": "shut the lid"}],
	&"wind_up": ["", {"A": "hold in the wind"}], &"wind_along": ["", {"A": "hold: it carries you"}], &"look": ["", {"X": "look closer"}], &"touch": ["", {"X": "touch"}], &"hold_it": ["", {"X": "hold"}]}
var about := &""                         # which thing the word over it is about,
var does := "Touch"                      # and what her hand does there
var says := {}                           # with thumbs: letter: what it does
var says_now := 0.0
var _thing := &""                        # the word over a thing: about what, for how long, and where it stands
var _thing_for := 0.0
var _thing_gone := 9.0
var riding := 0.0                         # what she could touch goes up or down with her by this much
var _spot := Vector2.INF
var dark: ColorRect
var hint := &""
# a word says itself once and goes (0.67). Who has seen it twice is only told again after standing there as if she did not know
const STAY := 3.8                        # seconds that it stands there
const AGAIN := 24.0                      # and still there after so long: once more
const UNSURE := 7.0                      # so long before a word that is known comes again
const ALWAYS: Array[StringName] = [&"air", &"checkpoint", &"hold_it"]       # these go when they are no longer true
const OVER := 3.4                        # seconds that the word over a thing stands there,
const OVER_AGAIN := 13.0                 # and comes once more, if she is still there
var _told := {}                          # word: how often it has been seen in this journey
var _word := &""
var _word_for := 0.0
var _word_gone := 0.0
var _word_counted := false
var over := Vector2.INF                  # what the hint is about, in the world: then it stands there, and not below
var _title: VBoxContainer
var _hint: Control
var _count: Label
var _menu: Menu
var _shade: ColorRect
var _bars: Array[ColorRect] = []
var _line: Label
var _bubbles: HBoxContainer
var _petals: HBoxContainer
var _skip: Label
var _skip_ring: Control                  # fills while the button is held
var _skip_full := 0.0
var _skip_on := false
var _skip_left := 0.0
var _saying: Tween
var may_pause := true
var _title_tween: Tween
var _pad: bool = Controls.pad
var _count_left := 0.0
var _font := FontVariation.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100                          # after the camera: a word over a thing trembles if it is put down before the picture has moved
	if "--clean" in OS.get_cmdline_user_args(): hide()          # filming without words
	_font.base_font = load("res://assets/fonts/Alegreya.ttf")
	_title = VBoxContainer.new()
	_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_title.offset_top = 190.0
	add_child(_title)
	_title.modulate.a = 0.0
	_hint = Line.new()
	_hint.modulate.a = 0.0
	add_child(_hint)
	_bubble = Line.new()                            # the same, over a thing in the world
	_bubble.modulate.a = 0.0
	add_child(_bubble)
	_count = _label("", 32)
	_count.position = Vector2(56, 40)
	_count.modulate.a = 0.0
	add_child(_count)
	dark = ColorRect.new()
	dark.color = Color(0.02, 0.03, 0.02)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	move_child(dark, 0)
	if Controls.touch:
		_pad = true                                    # the buttons on the glass carry a gamepad's letters
		var glass: Control = (load("res://src/touch.gd") as GDScript).new()
		glass.set(&"page", self)
		add_child(glass)
	_make_menu()


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override(&"font", _font)
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", CREAM)
	l.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override(&"shadow_outline_size", 12)
	return l


func _make_menu() -> void:
	_shade = ColorRect.new()
	_shade.color = Color(0.02, 0.03, 0.02, 0.54)                 # the forest steps back, and
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.hide()
	add_child(_shade)
	_menu = Menu.new()
	_menu.closed.connect(resume)
	_shade.add_child(Menu.night())                              # the words stand where they stand on the title screen
	_shade.add_child(_menu)


func _paused_page() -> Array:
	return [["Paused"], ["Continue", _menu.back], ["Return to the last checkpoint", func() -> void: resume(); return_to_light.emit()],
		["What the forest taught", _menu.open.bind(_learned)],
		["Restart chapter", _menu.open.bind(_menu.sure.bind("Start this chapter over? What you found in it is lost.", "Yes, start over", func() -> void: resume(); begin_again.emit()))],
		["Settings", _menu.open.bind(_menu.settings)], ["Main menu", func() -> void: resume(); leave.emit(); Journey.title()]]


## Everything she has learned so far, and what is still to come.
func _learned() -> Array:
	var out: Array = [["What the forest taught her"]]
	var she := get_parent().get_node_or_null(^"Traveller") as Traveller
	for k: StringName in Chapter.WISDOM: out.append([(Chapter.WISDOM[k][0] + "      " + Line.plain(Chapter.WISDOM[k][3 if _pad else 2])) if she != null and she.wisdom.has(k) else "..."])
	out.append(["Back", _menu.back])
	return out


func pause() -> void:
	if _shade.visible or not may_pause: return
	_shade.show()
	_quiet(true)
	get_tree().paused = true
	_menu.clear()
	_menu.open(_paused_page)


func resume() -> void:
	_menu.clear()
	_shade.hide()
	_quiet(false)
	Input.action_release(&"strike")          # B has only closed the menu
	get_tree().paused = false


## While the menu is open nothing else is written: two texts over each other cannot be read.
func _quiet(on: bool) -> void:
	for c: CanvasItem in [_title, _hint, _bubble, _line, _skip]: if c != null: c.visible = not on


func _input(event: InputEvent) -> void:
	if event is InputEventKey and not Controls.touch: _pad = false
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5: _pad = true
	if not event.is_action_pressed(&"pause") and not (event.is_action_pressed(&"ui_cancel") and _shade.visible): return
	get_viewport().set_input_as_handled()
	if _shade.visible: _menu.back()
	else: pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _shade != null and OS.get_cmdline_user_args().is_empty(): pause()       # another window came in front


## Dark bars above and below, for scenes that play by themselves. They are seen on every screen: until 0.97 a phone, which is long itself, had almost none.
var _barred := false
## How thick one of them is here. On 16:9 the picture between them is 1920 x 844; on anything longer each still takes its share of the height, and the storyteller's words stand in the lower one.
func bar() -> float:
	var view := get_viewport().get_visible_rect().size
	return clampf((view.y - view.x * 844.0 / 1920.0) * 0.5, view.y * 0.082, maxf(118.0, view.y * 0.109))


## The phone has been turned, or its own bars have gone: they fit again at once.
func _bars_fit() -> void:
	if not _barred or _bars.is_empty(): return
	_bars[0].offset_bottom = bar()
	_bars[1].offset_top = -bar()


func bars(on: bool, seconds := 1.2) -> void:
	_barred = on
	var thick := bar()
	if _bars.is_empty():
		get_viewport().size_changed.connect(_bars_fit)
		for i in 2:
			var b := ColorRect.new()
			b.color = Color.BLACK
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
			add_child(b)
			move_child(b, 0)
			_bars.append(b)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_bars[0], ^"offset_bottom", thick if on else 0.0, seconds)
	t.tween_property(_bars[1], ^"offset_top", -thick if on else 0.0, seconds)


## A small word at the top while the opening plays.
func may_skip(on: bool) -> void:
	if _skip == null:
		_skip = _label("", 34)
		_skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_skip.offset_right = -60.0
		_skip.offset_top = 40.0 if not _barred else clampf((bar() - 46.0) * 0.5, 14.0, 40.0)
		_skip.modulate.a = 0.0
		add_child(_skip)
		_skip_ring = Control.new()
		_skip_ring.position = Vector2(-28.0, 20.0)
		_skip_ring.draw.connect(_draw_ring)
		_skip.add_child(_skip_ring)
	_skip_on = on
	_how_to_skip()


## The scene is over, skipped or not: nothing of it stays on the page.
func skip_gone() -> void:
	if _skip == null: return
	_skip_on = false
	_skip_left = 0.0
	_skip_full = 0.0
	_skip_ring.queue_redraw()
	create_tween().tween_property(_skip, ^"modulate:a", 0.0, 0.3)


func _how_to_skip() -> void: _skip.text = Line.plain(WORDS[&"skip"][1 if Controls.pad else (2 if Controls.touch else 0)])


func _draw_ring() -> void:
	_skip_ring.draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 40, Color(1.0, 0.92, 0.74, 0.35), 2.5, true)
	if _skip_full > 0.01: _skip_ring.draw_arc(Vector2.ZERO, 12.0, -PI / 2.0, -PI / 2.0 + TAU * _skip_full, 40, Color(1.0, 0.72, 0.30), 5.0, true)


## Every frame of a scene: how long the button has been held, 0..1. Any press shows how to skip, also when the words had gone.
func skip_held(share: float, delta: float) -> void:
	if _skip == null: return
	_skip_left = 1.8 if share > 0.0 else maxf(0.0, _skip_left - delta)
	if share > 0.0 and _skip_full <= 0.0: _how_to_skip()
	_skip.modulate.a = move_toward(_skip.modulate.a, 0.95 if _skip_left > 0.0 else (0.6 if _skip_on else 0.0), delta * (6.0 if share > 0.0 else 0.9))
	_skip_full = share
	_skip_ring.queue_redraw()


## One line of story, low in the picture.
func say(text: String, seconds := 4.0) -> void:
	if _line == null:
		_line = _label("", 44)
		_line.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		_line.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_line.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_line.offset_bottom = -34.0                    # inside the dark bar
		_line.modulate.a = 0.0
		add_child(_line)
	if _saying != null: _saying.kill()
	_line.offset_bottom = -34.0 if not _barred else -clampf((bar() - 60.0) * 0.5, 12.0, 34.0)          # in the middle of the dark bar
	_line.text = text
	_line.modulate.a = 0.0
	_behind_words()
	_saying = create_tween()
	_saying.tween_property(_line, ^"modulate:a", 1.0, 0.9)
	_saying.tween_interval(seconds)
	_saying.tween_property(_line, ^"modulate:a", 0.0, 0.9)


## Where the dark bars are thin the words stand on the picture itself: a soft dusk behind them keeps them readable.
var _dusk: TextureRect

func _behind_words() -> void:
	var on_picture := _barred and bar() < 80.0
	if _dusk == null:
		if not on_picture: return
		var ramp := GradientTexture2D.new()
		ramp.gradient = Gradient.new()
		ramp.gradient.set_color(0, Color(0.03, 0.03, 0.02, 0.0))
		ramp.gradient.set_color(1, Color(0.03, 0.03, 0.02, 0.88))
		ramp.gradient.add_point(0.5, Color(0.03, 0.03, 0.02, 0.62))
		ramp.fill_from = Vector2(0, 0)
		ramp.fill_to = Vector2(0, 1)
		_dusk = TextureRect.new()
		_dusk.texture = ramp
		_dusk.stretch_mode = TextureRect.STRETCH_SCALE
		_dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dusk.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_dusk.offset_top = -230.0
		add_child(_dusk)
		move_child(_dusk, 0)
	_dusk.visible = on_picture


## Her air, as a row of bubbles over the hint line. below 0: hidden.
func breath(left: float) -> void:
	if _bubbles == null:
		_bubbles = HBoxContainer.new()
		_bubbles.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_bubbles.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_bubbles.offset_top = 46.0
		_bubbles.add_theme_constant_override(&"separation", 10)
		_bubbles.modulate.a = 0.0
		for i in 8:
			var b := Panel.new()
			var ball := StyleBoxFlat.new()
			ball.bg_color = Color(0.72, 0.96, 0.92, 0.75)
			ball.border_color = Color(0.95, 1.0, 0.96, 0.95)
			ball.set_border_width_all(3)
			ball.set_corner_radius_all(14)
			b.add_theme_stylebox_override(&"panel", ball)
			b.custom_minimum_size = Vector2(26, 26)
			_bubbles.add_child(b)
		add_child(_bubbles)
	_bubbles.modulate.a = move_toward(_bubbles.modulate.a, 1.0 if left >= 0.0 else 0.0, 0.06)
	if left < 0.0: return
	for i in 8: (_bubbles.get_child(i) as Control).modulate.a = clampf(left * 8.0 - i, 0.12, 1.0)


## Her strength, as Mahua petals in the corner.
func petals(left: float, of: int, show_them: bool) -> void:
	if _petals == null:
		_petals = HBoxContainer.new()
		_petals.position = Vector2(50, 92)
		_petals.add_theme_constant_override(&"separation", -8)
		_petals.modulate.a = 0.0
		for i in of:
			var p := TextureRect.new()
			p.texture = load("res://assets/environment/chapter1/flower.webp")
			p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			p.custom_minimum_size = Vector2(62, 68)
			p.pivot_offset = Vector2(31, 34)
			_petals.add_child(p)
		add_child(_petals)
	if not _bars.is_empty() and _bars[0].offset_bottom > 20.0: show_them = false; _petals.modulate.a = 0.0
	_petals.modulate.a = move_toward(_petals.modulate.a, 1.0 if show_them else 0.0, 0.05)
	for i in of:
		var p := _petals.get_child(i) as TextureRect
		var full := clampf(left - i, 0.0, 1.0)
		p.modulate = p.modulate.lerp(Color(0.16, 0.16, 0.18, 0.75).lerp(Color.WHITE, full), 0.2)
		p.scale = p.scale.lerp(Vector2.ONE * (0.78 + 0.22 * full), 0.2)


func wince() -> void:
	if _petals == null: return
	var t := _petals.create_tween()
	for i in 4: t.tween_property(_petals, ^"position:x", 50.0 + (9.0 if i % 2 == 0 else -9.0), 0.04)
	t.tween_property(_petals, ^"position:x", 50.0, 0.05)


## A thing learned: its name, its line, its use.
var _use: Control                        # the line that says how it is used
func wisdom(of: Array) -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.offset_top = 64.0                                 # high up: she must stay in sight
	box.add_theme_constant_override(&"separation", 0)
	for l: Array in [[of[0], 76], [of[1], 40]]: box.add_child(_label(l[0], l[1]))
	_use = Line.new()
	_use.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_use.text = of[3] if _pad else of[2]
	box.add_child(_use)
	box.modulate.a = 0.0
	add_child(box)
	var t := box.create_tween()
	t.tween_property(box, ^"modulate:a", 1.0, 0.7)
	t.tween_interval(5.2)
	t.tween_property(box, ^"modulate:a", 0.0, 1.0)
	t.tween_callback(box.queue_free)


## A card at one side with one true thing on it. Nothing stops for it: it goes when she walks on.
var _card: Control
func card(head: String, words: String) -> void:
	if _card != null: return
	var k := 1.34 if Controls.touch else 1.0                       # on the glass the words must be larger
	var wide := (940.0 if Controls.touch else 680.0)
	_card = Control.new()
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ground := TextureRect.new()
	ground.texture = load("res://assets/environment/old_house/card.webp")
	ground.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ground.size = Vector2(wide, wide * 640.0 / 1040.0)
	ground.position = Vector2(-wide - 70.0, -wide * 0.36)
	_card.add_child(ground)
	var pill := Panel.new()
	var paint := StyleBoxFlat.new()
	paint.bg_color = Color(0.93, 0.74, 0.44)
	paint.set_corner_radius_all(int(30 * k))
	pill.add_theme_stylebox_override(&"panel", paint)
	pill.position = Vector2(wide * 0.085, wide * 0.135)
	pill.size = Vector2(330.0 * k, 58.0 * k)
	ground.add_child(pill)
	var title := _label(head, int(32 * k))
	title.add_theme_color_override(&"font_color", Color(0.16, 0.09, 0.07))
	title.add_theme_constant_override(&"shadow_outline_size", 0)
	title.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0))
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pill.add_child(title)
	var line := _label(words, int(36 * k))
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_constant_override(&"line_spacing", 2)
	line.position = Vector2(wide * 0.09, wide * 0.135 + 74.0 * k)
	line.size = Vector2(wide * 0.80, wide * 0.3)
	ground.add_child(line)
	_card.modulate.a = 0.0
	add_child(_card)
	ground.pivot_offset = Vector2(ground.size.x * 0.5, 0.0)
	ground.scale = Vector2(1.0, 0.90)
	var t := _card.create_tween().set_parallel()
	t.tween_property(_card, ^"modulate:a", 1.0, 0.35)
	t.tween_property(ground, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func card_gone() -> void:
	if _card == null: return
	var c := _card
	_card = null
	var t := c.create_tween()
	t.tween_property(c, ^"modulate:a", 0.0, 0.25)
	t.tween_callback(c.queue_free)


## A word over a thing or over her head: the key, and what it does. at: in the world. Vector2.INF: none.
var _bubble: Control
var _look := Vector2.INF
func bubble(at: Vector2) -> void: _look = at


func _write(delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var way := 1 if _pad else 0
	var speaks := _speaks(delta)
	var at := _look if _look != Vector2.INF else (over if hint != &"" else Vector2.INF)
	var what := &"look" if _look != Vector2.INF else (StringName(String(hint) + String(about)) if at != Vector2.INF else &"")
	var thing := _over_it(what, at, delta)
	var below := hint != &"" and over == Vector2.INF and speaks
	if Controls.touch:
		var key := &"look" if _look != Vector2.INF else hint
		var of: Dictionary = THUMBS[key][1] if (thing or below) and THUMBS.has(key) else {}
		if thing and key == &"touch": of = {"X": does.to_lower()}
		var wanted := not of.is_empty()
		if wanted and of != says and says_now > 0.02: wanted = false          # first the old word goes
		elif wanted: says = of
		says_now = move_toward(says_now, 1.0 if wanted else 0.0, delta * (3.0 if wanted else 2.2))
		_bubble.modulate.a = 0.0
		var line: String = (THUMBS[hint][0] if THUMBS.has(hint) else WORDS[hint][1]) if below else ""
		below = line != ""
		_say_below(line, below, view, delta)
		return
	if thing: _change(_bubble, (WORDS[&"look"][way] if _look != Vector2.INF else (WORDS[&"touch"][way].get_slice(" ", 0) + "  " + does if hint == &"touch" else WORDS[hint][way])), delta)
	if _spot != Vector2.INF:
		if riding != 0.0: _spot.y += riding
		riding = 0.0
		var p: Vector2 = get_viewport().get_canvas_transform() * _spot - Vector2(_bubble.size.x * 0.5, _bubble.size.y + 14.0)
		_bubble.position = p.clamp(Vector2(40, 40), view - _bubble.size - Vector2(40, 130))
	if not thing: _bubble.modulate.a = move_toward(_bubble.modulate.a, 0.0, delta * 1.9)
	_say_below(WORDS[hint][way] if below else "", below, view, delta)


## The word over a thing comes when she is there, says itself, and goes, while she may stay. It stands where it came: it does not follow her about.
func _over_it(what: StringName, at: Vector2, delta: float) -> bool:
	if what == &"":
		_thing_gone += delta
		if _thing_gone > 2.5: _thing = &""; _thing_for = 0.0          # only stepped aside: the same word goes on where it was
		return false
	_thing_gone = 0.0
	if what != _thing: _thing = what; _thing_for = 0.0
	if _thing_for <= 0.0: _spot = at
	elif absf(_spot.x - at.x) > 150.0 or what == &"look": _spot = _spot.lerp(at, 1.0 - exp(-6.0 * delta))          # the deer moves, and so does she before the wall
	_thing_for += delta
	return _thing_for > 0.12 and fmod(_thing_for, OVER_AGAIN) < OVER or hint == &"hold_it" and _look == Vector2.INF


## A new word comes only once the old one is gone: words do not change before one's eyes.
func _change(line: Control, text: String, delta: float) -> void:
	if line.text != text:
		if line.modulate.a > 0.02: line.modulate.a = move_toward(line.modulate.a, 0.0, delta * 5.0); return
		line.text = text
	line.modulate.a = move_toward(line.modulate.a, 1.0, delta * 3.4)


func _say_below(text: String, on: bool, view: Vector2, delta: float) -> void:
	if on:
		_hint.widest = minf(1300.0, view.x - (1000.0 if Controls.touch else 240.0))          # clear of the buttons on the glass
		_change(_hint, text, delta)
	else: _hint.modulate.a = move_toward(_hint.modulate.a, 0.0, delta * 1.5)
	_hint.position = Vector2((view.x - _hint.size.x) * 0.5, view.y - 58.0 - _hint.size.y)          # well inside the picture, whatever covers its edge


func _seen(what: StringName) -> int:
	if _told.is_empty(): _told = Journey.read("told"); _told[&"_"] = 0
	return int(_told.get(String(what), 0))


## One more time that she has met it. Kept with the journey: a new one is told everything again.
func met(what: StringName) -> void:
	_told[String(what)] = _seen(what) + 1
	if get_parent().get(&"_saves") != true: return
	var all := Journey.read("told")
	all[String(what)] = _told[String(what)]
	Journey.write("told", all)


## May the word below be seen now?
func _speaks(delta: float) -> bool:
	if hint != _word:
		_word_gone = _word_gone + delta if hint == &"" else 0.0
		if hint == &"" and _word_gone < 3.0: return false                    # she only stepped aside: the same word goes on where it was
		_word = hint
		_word_for = 0.0
		_word_gone = 0.0
		_word_counted = false
	if hint == &"" : return false
	_word_gone = 0.0
	if hint in ALWAYS: return true
	_word_for += delta
	var from := UNSURE if _seen(hint) >= (3 if _word_counted else 2) and not Journey.early_help else 0.0
	var t := _word_for - from
	if t > 1.5 and not _word_counted: _word_counted = true; met(hint)
	return t > 0.0 and fmod(t, AGAIN) < STAY


## The keys that are named right now: touch.gd lights those buttons.
func named() -> PackedStringArray:
	var out: PackedStringArray = []
	if says_now > 0.3: out.append_array(PackedStringArray(says.keys()))
	if _hint.modulate.a > 0.3: out.append_array(_hint.keys)
	if _bubble.modulate.a > 0.3: out.append_array(_bubble.keys)
	if _use != null and is_instance_valid(_use): out.append_array(_use.keys)
	return out


func quiet() -> void:
	if _saying != null: _saying.kill()
	if _line != null: _line.modulate.a = 0.0


func _process(delta: float) -> void:
	if _dusk != null: _dusk.modulate.a = _line.modulate.a
	_write(delta)
	_count_left -= delta
	_count.modulate.a = move_toward(_count.modulate.a, 1.0 if _count_left > 0.0 else 0.0, delta * 2.5)


## A checkpoint: three words and a petal, in the corner, and gone again. Never in the way, never a sound of its own.
var _kept: HBoxContainer
var _said := -10000
func saved() -> void:
	if Time.get_ticks_msec() - _said < 2500: return          # two saves in one breath say it once
	_said = Time.get_ticks_msec()
	if _kept == null:
		_kept = HBoxContainer.new()
		_kept.add_theme_constant_override(&"separation", 12)
		_kept.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var petal := TextureRect.new()
		petal.texture = load("res://assets/environment/golden/petal_gold.webp")
		petal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		petal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		petal.custom_minimum_size = Vector2(34, 34)
		petal.pivot_offset = Vector2(17, 17)
		petal.name = "Petal"
		_kept.add_child(petal)
		_kept.add_child(_label("Game saved", 28))
		_kept.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_kept.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_kept.offset_right = -150.0 if Controls.touch else -64.0
		_kept.offset_top = 38.0
		add_child(_kept)
	_kept.modulate.a = 0.0
	var leaf := _kept.get_node(^"Petal") as Control
	leaf.rotation = -0.9
	var t := _kept.create_tween()
	t.tween_property(_kept, ^"modulate:a", 0.92, 0.7).set_delay(0.5)
	t.parallel().tween_property(leaf, ^"rotation", 0.15, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_delay(0.5)
	t.tween_interval(1.5)
	t.tween_property(_kept, ^"modulate:a", 0.0, 1.1)


func gathered(flowers: int, of_flowers: int, feathers: int, of_feathers: int) -> void:
	_count.text = "Mahua flowers  %d / %d" % [flowers, of_flowers] + ("        Feathers  %d / %d" % [feathers, of_feathers] if feathers > 0 else "")
	_count_left = 3.0


func song(done: int, of: int) -> void:
	_count.text = "The forest's songs  %d / %d" % [done, of]
	_count_left = 6.0


func title(big: String, small: String) -> void:
	for c in _title.get_children(): c.queue_free()
	_title.add_child(_label(big, 104))
	_title.add_child(_label(small, 42))
	_fading_title()
	_title_tween = create_tween()
	_title_tween.tween_property(_title, ^"modulate:a", 1.0, 1.6)


func _fading_title() -> void:
	if _title_tween != null: _title_tween.kill()


func clear_title() -> void:
	_fading_title()
	_title_tween = create_tween()
	_title_tween.tween_property(_title, ^"modulate:a", 0.0, 1.4)


func fade(to: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(dark, ^"color:a", to, seconds)
	await t.finished
