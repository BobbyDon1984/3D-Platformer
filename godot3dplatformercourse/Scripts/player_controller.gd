extends CharacterBody3D

signal OnTakeDamage(hp : int)
signal OnUpdateScore(score : int)

@export var health : int = 3

@export var move_speed : float = 3.0
@export var jump_force : float = 8.0
@export var gravity : float = 20.0

@onready var camera : Camera3D = $Camera3D
@onready var audio : AudioStreamPlayer3D = $AudioStreamPlayer3D

var coin_sfx : AudioStream = preload("res://Audio/coin.wav")
var take_damage_sfx : AudioStream = preload("res://Audio/take_damage.wav")

func _physics_process(delta: float) -> void:
	# gravity
	velocity.y -= gravity * delta
	
	# jump
	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = jump_force
	
	# movement
	var move_input : Vector2 = -Input.get_vector("move_right", "move_left", "move_backward", "move_forward")
	var move_direction : Vector3 = Vector3(move_input.x, 0, move_input.y)
	
	velocity.x = move_direction.x * move_speed
	velocity.z = move_direction.z * move_speed
	
	move_and_slide()

func _process(_delta: float) -> void:
	if global_position.y < -5:
		_game_over()

func take_damage(amount : int):
	health -= amount
	OnTakeDamage.emit(health)
	_play_sound(take_damage_sfx)
	
	if health <= 0: 
		call_deferred("_game_over")
	
func _game_over():
	PlayerStats.score = 0
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

func increase_score(amount : int):
	PlayerStats.score += amount
	OnUpdateScore.emit(PlayerStats.score)
	_play_sound(coin_sfx)

func _play_sound(sound : AudioStream):
	audio.stream = sound
	audio.play()
