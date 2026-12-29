# No class_name on purpose: see bloom.gd.
extends Gust
## The wind behind a screen (windscreen.gd): along the ridge, or upward. The screen says how strong it is.

var power := 0.0
var way := 0.0                           # px per second along
var from := Vector2.ZERO                 # the box it blows in
var to := Vector2.ZERO


func _ready() -> void: pass
func _process(_delta: float) -> void: pass
func strength() -> float: return power
func force() -> float: return way * power
func holds(at: Vector2) -> bool: return at.x > from.x and at.x < to.x and at.y > from.y and at.y < to.y
