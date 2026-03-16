extends RigidBody2D
class_name Meat

const min_pickup_velocity: float = 35.0

@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	hitbox.area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	var body = area.get_parent()
	if body is Player and linear_velocity.length() < min_pickup_velocity:
		MeatManager.add_meat(1)
		queue_free()
