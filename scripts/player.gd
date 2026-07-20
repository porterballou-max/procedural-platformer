class_name Player 
extends CharacterBody2D

@export var camera : Camera2D

@export var x_speed_to_accel_multiplier : Curve 
@export var ground_col : CollisionShape2D 
@export var air_col : CollisionShape2D
@export var animation_player : AnimationPlayer
@export var sprite_2d : Sprite2D

@export var lose_handler : LoseHandler 
@export var victory_handler : VictoryHandler 

@export var audio_player : AudioStreamPlayer
@export var sfx_jump : AudioStream
@export var sfx_double_jump : AudioStream 
@export var sfx_pickup_coin : AudioStream
@export var sfx_lose : AudioStream 

var _may_jump : bool = false 
var _may_double_jump : bool = false 

const DOUBLE_JUMP_HUNGER_PRICE : float = 10.0 
const DOUBLE_JUMP_SPEED : float = 60.0 

const GROUND_RUN_ACCEL : float = 90.0
#const GROUND_RUN_ACCEL : float = 300.0
const AIR_RUN_ACCEL : float = 10.0
const GROUND_DRAG : float = 6.0 
const AIR_DRAG : float = 0.3 
const JUMP_SPEED : float = 115.0 
const GRAVITY : float = 200.0 
const FALL_AMPLIFIER : float = 1.5
const COYOTE_TIME : float = 0.2

var _prev_grounded_state : bool = false 
var airborne_time : float = 0.0 

signal touched_flag 

var flag_a : Flag
var flag_b : Flag 
func on_touched_flag(flag : Flag) -> void: 
	# Set first flag 
	if not flag_a:
		flag_a = flag
	# Set second flag  
	elif not flag_b and flag != flag_a: 
		flag_b = flag 
	# Win when you touch first flag after touching first, second, first 
	elif flag_a and flag_b and flag == flag_a: 
		animation_player.play(&'win')
		victory_handler.player_win()
	touched_flag.emit(flag)

var hunger_component : HungerComponent

func _on_hunger_component_points_changed(old : float, offset : float) -> void:
	if offset > 0:
		audio_player.stream = sfx_pickup_coin
		audio_player.play()
	pass 

func get_hunger_component() -> HungerComponent:
	return hunger_component
	
func _ready() -> void:
	hunger_component = HungerComponent.new()
	hunger_component.max_points = 100
	hunger_component.current_points = 100
	hunger_component.decay_rate = 3 
	hunger_component.points_changed.connect(_on_hunger_component_points_changed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('ui_accept') and _may_jump and airborne_time <= COYOTE_TIME: 
		_may_jump = false 
		velocity.y = -1.0 * JUMP_SPEED
		audio_player.stream = sfx_jump
		audio_player.play()
		animation_player.play('jump', 0)
	elif event.is_action_pressed('ui_accept') and not is_on_floor() and _may_double_jump:
		hunger_component.change_points(-1.0 * DOUBLE_JUMP_HUNGER_PRICE)
		# cancel fall 
		if velocity.y > 0: velocity.y = 0
		velocity.y += -1.0 * DOUBLE_JUMP_SPEED 
		_may_double_jump = false
		audio_player.stream = sfx_jump
		audio_player.play() 
		
func _physics_process(delta: float) -> void:
	
	if Input.is_key_pressed(KEY_Q): 
		victory_handler.player_win()
	
	hunger_component.update(delta)
	
	# lose if you run out of HP 
	if hunger_component.current_points <= 0:
		animation_player.play(&'die')
		lose_handler.player_lose()
		set_physics_process(false)
		return 
	
	camera.position = Vector2(position.x, 200)
	
	var accel = GROUND_RUN_ACCEL if is_on_floor() else AIR_RUN_ACCEL
	var drag  = GROUND_DRAG      if is_on_floor() else AIR_DRAG 
	
	# Coll shape 
	#ground_col.disabled = !is_on_floor() 
	#air_col.disabled = is_on_floor() 
	
	if is_on_floor() != _prev_grounded_state:
		_prev_grounded_state = is_on_floor()
		# just hit the ground 
		if _prev_grounded_state:
			airborne_time = 0.0 
			_may_jump = true 
			_may_double_jump = true 
 	
	# Fall 
	if not is_on_floor():
		velocity.y += GRAVITY * (FALL_AMPLIFIER if velocity.y > 0 else 1.0) * delta 
		airborne_time += delta 
	
	# Run
	var turnaround_mult = 1 
	var run_axis = Input.get_axis('ui_left', 'ui_right')
	if sign(run_axis) != sign(velocity.x) and not is_on_floor():
		turnaround_mult = 1.5
	velocity.x += run_axis * accel * turnaround_mult * x_speed_to_accel_multiplier.sample(abs(velocity.x)) * delta 
	
	# Drag
	velocity.x -= velocity.x * drag * delta 
	
	# Animation
	if is_on_floor(): 
		if abs(velocity.x) > 12: 
			sprite_2d.flip_h = true if velocity.x < 0 else false 
			
			if run_axis != 0 and sign(run_axis) != sign(velocity.x): 
				animation_player.play(&'turnaround')
			else:
				if not animation_player.current_animation.get_basename() == &'walk':
					animation_player.play(&'walk')
		else:
			animation_player.play(&'idle')
		pass 
	else: 
		# If somewhat ascending
		if velocity.y < 0: 
			animation_player.play(&'jump')
		else:
			animation_player.play(&'fall')
	
	# Apply 
	move_and_slide()
	
	#_prev_grounded_state = is_on_floor()
	
	pass 
