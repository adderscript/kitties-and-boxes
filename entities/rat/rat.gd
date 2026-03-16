extends CharacterBody2D

enum State { IDLE, RUNNING }
var state: State = State.IDLE

const idle_max_speed: float = 40.0
const idle_acceleration: float = 5.0
const run_max_speed: float = 150.0
const run_acceleration: float = 100.0
const deceleration_speed: float = 50.0

var max_speed: float = idle_max_speed
var acceleration: float = idle_acceleration
var move_direction: float = 1.0

@export var meat_scene: PackedScene
const meat_fling_force: float = 200.0

@onready var health_manager: HealthManager = $HealthManager
@onready var wander_timer: Timer = $WanderTimer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	set_state(State.IDLE)
	
	health_manager.died.connect(_on_death)
	wander_timer.timeout.connect(_on_wander_timer_timeout)

func _physics_process(delta: float) -> void:
	# apply gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# handle behaviour
	if state == State.IDLE:
		velocity.x += move_direction * acceleration
		velocity.x = clampf(velocity.x, -max_speed, max_speed)
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration_speed)
	
	move_and_slide()
	_animate()

func _animate() -> void:
	# flip if facing left
	sprite.flip_h = move_direction < 0.0

func set_state(new_state: State) -> void:
	state = new_state
	
	if new_state == State.IDLE:
		wander_timer.start()
		max_speed = idle_max_speed
		acceleration = idle_acceleration
	if new_state == State.RUNNING:
		wander_timer.stop()
		max_speed = run_max_speed
		acceleration = run_acceleration

func take_damage(amount: float) -> void:
	health_manager.take_damage(amount)
	
	# flash red and tween back to normal
	var material = sprite.material
	material.set_shader_parameter("flashAmount", 1.0)
	
	var tween = create_tween()
	tween.tween_method(
		func(value): material.set_shader_parameter("flashAmount", value),
		1.0,
		0.0,
		0.2
	)

func _on_death() -> void:
	# create meat
	var meat = meat_scene.instantiate()
	meat.global_position = global_position
	
	# fling away
	var direction = Vector2(randf(), -1.0).normalized()
	meat.apply_central_impulse(direction * meat_fling_force)
	
	get_tree().current_scene.add_child(meat)
	queue_free()

func _on_wander_timer_timeout() -> void:
	move_direction = float([-1, 1].pick_random())
