extends Area2D
## A heart lying on the floor. Walking into it heals the player by one full heart.
## Made from code by isaac_rooms.gd (_spawn_hearts), so it needs no scene of its own.
## At full health it stays on the floor, so you can come back for it later.

const TEXTURE := preload("res://Assets/Sprites/Hearts/full_heart.png")
const HEAL_AMOUNT := 2        # health counts half hearts, so 2 = one full heart
const SIZE := 70.0            # how big the heart looks on the floor, in pixels
const PICKUP_RADIUS := 45.0

var _t := randf() * TAU       # so hearts in the same room don't bob in sync
var _sprite := Sprite2D.new()

func _ready() -> void:
	add_to_group("heart_pickup")
	_sprite.texture = TEXTURE
	_sprite.scale = Vector2.ONE * (SIZE / TEXTURE.get_width())
	add_child(_sprite)
	var shape := CircleShape2D.new()
	shape.radius = PICKUP_RADIUS
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

func _process(delta: float) -> void:
	_t += delta * 3.0
	_sprite.position.y = sin(_t) * 6.0   # small bob so it reads as a pickup

# Checked every physics frame (not just on body_entered) so standing on a heart
# at full health picks it up as soon as you get hurt.
var _touching := false   # player was on the heart last frame (so the "full" pop plays once per touch)

func _physics_process(_delta: float) -> void:
	var touching := false
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):   # enemies walking over it don't take it
			touching = true
	var just_touched := touching and not _touching
	_touching = touching
	if touching:
		_try_pickup(just_touched)

func _try_pickup(just_touched: bool) -> void:
	var health := get_tree().get_first_node_in_group("health_ui")
	if health == null:
		return
	if health.current_health >= health.max_health:
		if just_touched and health.has_method("pop_full"):
			health.pop_full()   # shake the health bar: "you're already full"
		return
	health.heal(HEAL_AMOUNT)
	set_physics_process(false)
	queue_free()
