extends CharacterBody2D
class_name Player

const jump_velocity: float = -400.0
const max_speed: float = 200.0
const acceleration_speed: float = 30.0
const deceleration_speed: float = 50.0

var is_running: bool = false
var is_facing_left: bool = false

const attack_delay: float = 0.3
var attack_timer: float = attack_delay

@onready var sprite: AnimatedSprite2D = $Flipable/AnimatedSprite2D
@onready var attack_point: Marker2D = $Flipable/AttackPoint
@onready var flipable: Node2D = $Flipable
@export var attack_scene: PackedScene

func _physics_process(delta: float) -> void:
	# apply gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# handle attacking
	if Input.is_action_pressed("attack") and attack_timer >= attack_delay:
		attack()
	
	# handle movement
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x += direction * acceleration_speed
		velocity.x = clampf(velocity.x, -max_speed, max_speed)
		is_running = true
		is_facing_left = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration_speed)
		is_running = false
	
	# update attack timer
	if attack_timer < attack_delay:
		attack_timer += delta
	
	move_and_slide()
	_animate()

func _animate() -> void:
	if sprite.get_animation() == "attack" and sprite.is_playing():
		return
	
	# play animations
	if is_running:
		sprite.play("run")
	else:
		sprite.play("idle")
	
	# flip sprite if facing left
	if is_facing_left:
		flipable.scale.x = -1.0
	else:
		flipable.scale.x = 1.0
	
	# animate jump
	if !is_on_floor():
		sprite.play("jump")

func attack() -> void:
	sprite.play("attack")
	
	# create attack
	var attack = attack_scene.instantiate()
	if is_facing_left:
		attack.position = Vector2(-attack_point.position.x, attack_point.position.y)
		attack.rotation = PI
	else:
		attack.position = attack_point.position
		attack.rotation = 0.0
	
	add_child(attack)
	attack_timer = 0.0
