extends Node
class_name HealthManager

@export var max_health: float = 100.0
var health: float

signal died

func _ready() -> void:
	health = max_health

func take_damage(amount: float) -> void:
	health = max(0, health - amount)
	if health <= 0:
		died.emit()
