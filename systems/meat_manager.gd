extends Node

var meat_amount: int = 0
signal meat_amount_changed(new_amount)

func add_meat(amount: int) -> void:
	meat_amount += amount
	meat_amount_changed.emit(meat_amount)
