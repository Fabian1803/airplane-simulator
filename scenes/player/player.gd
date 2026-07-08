extends CharacterBody3D

# --- Configuración de movimiento ---
var max_speed = 200.0
var min_speed = 100.0
var current_speed = 150.0
var acceleration = 5.0
var rotation_speed = 0.2       # Velocidad de giro (timón con flechas)
var pitch_speed = 1.5          # Velocidad de cabeceo (W/S)
var roll_speed = 2.0           # Velocidad de inclinación lateral (A/D)
var lift = 8.0                 # Fuerza de sustentación
var turn_speed = 0.5           # Velocidad de giro por inclinación (alabeo)
var camera_return_speed = 1.0
var camera_max_pitch = 0.8     # Límite vertical de la cámara
# Configuración de cámara/mouse
var mouse_sensitivity = 0.002
var camera_pitch = 0.0
var camera_yaw = 0.0

# Referencias
@onready var airplane_model = $AvionConPiloto
@onready var camera_pivot = $pivot
@onready var camera = $pivot/camera

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)  # Capturar ratón

func _input(event):	
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -camera_max_pitch, camera_max_pitch)
		camera_yaw = clamp(camera_yaw - event.relative.x * mouse_sensitivity * 0.5, -2.5, 2.5)
		camera_pivot.rotation.x = camera_pitch
		camera_pivot.rotation.y = camera_yaw

func _process(delta):
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if abs(camera_pitch) > 0.01:
			camera_pitch = lerp(camera_pitch, 0.0, delta * camera_return_speed)
			camera_pivot.rotation.x = camera_pitch
		if abs(camera_yaw) > 0.01:
			camera_yaw = lerp(camera_yaw, 0.0, delta * camera_return_speed)
			camera_pivot.rotation.y = camera_yaw



func _physics_process(delta):
	# --- Aceleración/Frenado ---
	if Input.is_action_pressed("shift"):
		current_speed = lerp(current_speed, max_speed, delta * acceleration)
	elif Input.is_action_pressed("ctrl"):
		current_speed = lerp(current_speed, min_speed, delta * acceleration)
	
	# Movimiento hacia adelante (basado en la velocidad actual)
	velocity = -transform.basis.z * current_speed
	
	# --- Controles de vuelo ---
	# 1. Inclinación lateral (A/D -> Alabeo)
	var roll_input = 0.0
	if Input.is_action_pressed("a"):
		roll_input = 1.0  # Inclinar a la izquierda
	elif Input.is_action_pressed("d"):
		roll_input = -1.0  # Inclinar a la derecha
	
	# Aplicar inclinación al modelo (visual)
	airplane_model.rotation.z = lerp(airplane_model.rotation.z, -roll_input * 1.0, delta * roll_speed)
	
	# Giro progresivo por inclinación (física)
	if abs(roll_input) > 0.1:  # Si hay inclinación
		rotate_y(roll_input * turn_speed * delta)  # Gira en la dirección de la inclinación
	
	# 2. Cabeceo (W/S -> Pitch)
	if Input.is_action_pressed("w"):
		airplane_model.rotation.x = lerp(airplane_model.rotation.x, 0.5, delta * pitch_speed)
		velocity.y -= lift * 5.5  # Subir suavemente
	elif Input.is_action_pressed("s"):
		airplane_model.rotation.x = lerp(airplane_model.rotation.x, -0.5, delta * pitch_speed)
		velocity.y += lift * 5.5  # Bajar suavemente
	else:
		airplane_model.rotation.x = lerp(airplane_model.rotation.x, 0.0, delta * pitch_speed)
	
	# 3. Timón (Flechas izquierda/derecha -> Ajuste fino de giro)
	if Input.is_action_pressed("ui_left"):
		rotate_y(rotation_speed * delta)
	elif Input.is_action_pressed("ui_right"):
		rotate_y(-rotation_speed * delta)
	
	# Gravedad (opcional)
	velocity.y -= 1.0
	
	  # Aplicar inclinación a la cámara (roll)
	var target_camera_roll = -roll_input * -0.5  # Ajusta este valor para más/menos inclinación
	camera_pivot.rotation.z = lerp(camera_pivot.rotation.z, target_camera_roll, delta * 2.0)
	# Aplicar cabeceo a la cámara basado en el movimiento del avión
	var target_camera_pitch = airplane_model.rotation.x * -0.7  # Ajusta este factor
	camera_pivot.rotation.x = lerp(camera_pivot.rotation.x, camera_pitch + target_camera_pitch, delta * 13.0)
	# Mover el avión
	move_and_slide()

	if Input.is_action_just_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
