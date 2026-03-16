extends Control

@onready var label: Label = $Label

func _ready() -> void:
	MeatManager.meat_amount_changed.connect(_on_meat_amount_changed)

func _on_meat_amount_changed(new_amount: int) -> void:
	label.text = str(new_amount).pad_zeros(2)
