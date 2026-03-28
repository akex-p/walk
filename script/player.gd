extends CharacterBody3D
class_name Player

enum State {
	WALK,
	PHONE
}

@export_group("Speed")
@export var base_speed: float = 3.0
@export var sprint_speed: float = 6.0
@export_group("Interpolations")
@export var acceleration: float = 1.0
@export var breaking: float = 10.0
@export var turning: float = 5.0
@export var opening: float = 5.0

@onready var head: Node3D = $Head
@onready var animation_player_walk: AnimationPlayer = $AnimationPlayerWalk
@onready var phone: Sprite3D = $Body/Phone
@onready var marker_phone_use: Marker3D = $MarkerPhoneUse
@onready var marker_phone_close: Marker3D = $MarkerPhoneClose
@onready var marker_phone_open: Marker3D = $MarkerPhoneOpen
@onready var flashlight: SpotLight3D = $Body/Phone/Flashlight
@onready var audio_player_ui: AudioStreamPlayer3D = $Body/Phone/AudioPlayerUI
@onready var audio_player_music: AudioStreamPlayer3D = $Body/Phone/AudioPlayerMusic

var speed: float = base_speed
var current_speed: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var is_sprint_toggled: bool = false
var initial_y_rotation: float
var cur_state: State

var is_turning_around: bool = false
var ignore_input: bool = false
var is_light_toggled: bool = false
var is_music_toggled: bool = false

func _ready() -> void:
	flashlight.visible = is_light_toggled

func _input(event):
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.2):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.is_released():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	if not is_on_floor(): 
		velocity.y -= gravity * delta
	
	if ignore_input: return
	
	is_turning_around = Input.is_action_pressed("turn")
	
	if Input.is_action_just_pressed("phone"):
		cur_state = State.PHONE
	
	if Input.is_action_just_released("phone"):
		cur_state = State.WALK
	
	if cur_state == State.WALK:
		# phone
		if is_light_toggled or is_music_toggled:
			phone.position = lerp(phone.position, marker_phone_use.position, delta * opening)
		else:
			phone.position = lerp(phone.position, marker_phone_close.position, delta * opening)
		
		# turn
		if Input.is_action_pressed("turn"):
			head.rotation.y = lerp_angle(head.rotation.y, deg_to_rad(initial_y_rotation - 180.0), turning * delta)
		else:
			head.rotation.y = lerp_angle(head.rotation.y, deg_to_rad(initial_y_rotation), turning * delta)
		
		# sprint
		if Input.is_action_just_pressed("toggle_sprint"):
			is_sprint_toggled = !is_sprint_toggled
		if Input.is_action_pressed("sprint") or not Input.is_action_pressed("forward"):
			is_sprint_toggled = false
		var is_sprinting = is_sprint_toggled or Input.is_action_pressed("sprint")
		speed = sprint_speed if is_sprinting else base_speed
		
		# movement
		if Input.is_action_pressed("forward") and not Input.is_action_pressed("turn"):
			velocity.z = lerp(velocity.z, speed, acceleration * delta)
			_play_headbob(1.0)
		else:
			velocity.z = lerp(velocity.z, 0.0, breaking * delta)
			_play_headbob(0.0)
		
		move_and_slide()
	else:
		phone.position = lerp(phone.position, marker_phone_open.position, delta * opening)
		head.rotation.y = lerp_angle(head.rotation.y, deg_to_rad(initial_y_rotation), turning * delta)
		velocity.z = lerp(velocity.z, 0.0, breaking * delta)
		_play_headbob(0.0)
		
		if Input.is_action_just_pressed("forward"):
			audio_player_ui.play()
			is_light_toggled = !is_light_toggled
			flashlight.visible = is_light_toggled
		
		if Input.is_action_just_pressed("turn"):
			audio_player_ui.play()
			is_music_toggled = !is_music_toggled
			audio_player_music.playing = is_music_toggled
		
	current_speed = Vector3.ZERO.distance_to(get_real_velocity())


func _play_headbob(moving):
	if moving and is_on_floor():
		var anim = "sprint" if (speed > base_speed + 0.1) else "walk"
		animation_player_walk.play(anim, 0.25)
		animation_player_walk.speed_scale = (current_speed / base_speed) * 1.75
	else:
		animation_player_walk.speed_scale = 1.0
		animation_player_walk.play("RESET", 1.0)
