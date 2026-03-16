extends Area2D

const lifetime: float = 0.6
var speed: float = 100.0
var velocity: float = speed
var velocity_damp: float = 0.935

const damage: float = 1.0

var hit_bodies: Array[CharacterBody2D] = []

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color("#000000", 0.0), lifetime).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	area_entered.connect(_on_area_entered)
	tween.finished.connect(func(): queue_free())

func _process(delta: float) -> void:
	# move forward
	position += transform.x * velocity * delta
	
	# reduce velocity
	velocity *= velocity_damp

func _on_area_entered(area: Area2D) -> void:
	var body = area.get_parent()
	if body in hit_bodies:
		return
	if body.is_in_group("enemy"):
		hit_bodies.append(body)
		body.take_damage(damage)
