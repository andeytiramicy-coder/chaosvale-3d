extends Node3D

@export var target: Node3D        # Сюда в Инспекторе перетащи своего Player
@export var smooth_speed := 8.0   # Скорость плавности (меньше — мягче, больше — жёстче)

func _ready() -> void:
	var spring := SpringArm3D.new()
	spring.spring_length = 10.0
	spring.collision_mask = 0
	spring.rotation_degrees = Vector3(-35.0,0.0,0.0)
	spring.position = Vector3(0.0,1.0,0.0)
	add_child(spring)
	
	var cam := Camera3D.new()
	spring.add_child(cam)
	cam.make_current()

func _physics_process(delta: float) -> void:
	if not target:
		target = get_tree().get_first_node_in_group("player")
		if not target:
			return
		# Плавно тянем точку камеры к позиции игрока
		global_position = global_position.lerp(target.global_position, smooth_speed * delta)
