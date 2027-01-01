# No class_name on purpose: see bloom.gd.
extends Gust
## The wind behind a screen (windscreen.gd): along the ridge, or upward. The screen says how strong it is.

var power := 0.0
var way := 0.0                           # px per second along
var from := Vector2.ZERO                 # the box it blows in
var to := Vector2.ZERO


func _ready() -> void: add_to_group(&"wind_of_its_own")
func _process(_delta: float) -> void: pass
func strength() -> float: return power
func force() -> float: return way * power
func draft() -> Vector4: return Vector4((from.x + to.x) * 0.5, (from.y + to.y) * 0.5, (to.x - from.x) * 0.5, power * (signf(way) if way != 0.0 else 0.25))
func holds(at: Vector2) -> bool: return at.x > from.x and at.x < to.x and at.y > from.y and at.y < to.y
