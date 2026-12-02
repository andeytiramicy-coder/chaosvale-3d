extends CharacterBody3D

var speed: float = 7.0
var gravity: float = 24.0

# Переменные для суставов, чтобы двигать их в _physics_process
var left_leg_joint: Node3D
var right_leg_joint: Node3D
var left_arm_joint: Node3D
var right_arm_joint: Node3D
var walk_time: float = 0.0

func _ready() -> void:
	add_to_group("player")          
	position = Vector3(0.0, 1.0, 0.0)
	# 1. Общая физическая капсула столкновений
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	col.shape = cap
	col.position = Vector3(0, 0.85, 0)
	add_child(col)

	# 2. Туловище (цилиндр)
	var torso := _make_cylinder(0.22, 0.18, 0.65, Color(0.2, 0.45, 0.85))
	torso.position = Vector3(0, 0.95, 0)
	add_child(torso)

	# 3. Голова (шар)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	head.mesh = sphere
	head.position = Vector3(0, 1.50, 0)
	head.material_override = _make_color(Color(0.95, 0.80, 0.68))
	add_child(head)

	# 4. Ноги (создаём сустав в бедре, а цилиндр ноги опускаем вниз)
	left_leg_joint = _create_limb(Vector3(-0.12, 0.62, 0), 0.07, 0.62, Color(0.18, 0.20, 0.25))
	right_leg_joint = _create_limb(Vector3(0.12, 0.62, 0), 0.07, 0.62, Color(0.18, 0.20, 0.25))

	# 5. Руки (создаём сустав в плече, а цилиндр руки опускаем вниз)
	left_arm_joint = _create_limb(Vector3(-0.29, 1.22, 0), 0.06, 0.55, Color(0.95, 0.80, 0.68))
	right_arm_joint = _create_limb(Vector3(0.29, 1.22, 0), 0.06, 0.55, Color(0.95, 0.80, 0.68))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var input_z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	var input_y := float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_SHIFT))
	var dir := Vector3(input_x, input_y, input_z).normalized()

	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	velocity.y = dir.y * speed
	move_and_slide()

	# Анимация качания рук и ног при движении
	if dir != Vector3.ZERO:
		# Поворачиваем всего человечка лицом в сторону бега
		rotation.y = atan2(dir.x, dir.z)
		
		walk_time += delta * 12.0
		var swing := sin(walk_time) * 35.0
		left_leg_joint.rotation_degrees.x = swing
		right_leg_joint.rotation_degrees.x = -swing
		left_arm_joint.rotation_degrees.x = -swing * 0.8
		right_arm_joint.rotation_degrees.x = swing * 0.8
	else:
		# Плавный возврат в спокойную стойку
		left_leg_joint.rotation_degrees.x = lerpf(left_leg_joint.rotation_degrees.x, 0.0, 10.0 * delta)
		right_leg_joint.rotation_degrees.x = lerpf(right_leg_joint.rotation_degrees.x, 0.0, 10.0 * delta)
		left_arm_joint.rotation_degrees.x = lerpf(left_arm_joint.rotation_degrees.x, 0.0, 10.0 * delta)
		right_arm_joint.rotation_degrees.x = lerpf(right_arm_joint.rotation_degrees.x, 0.0, 10.0 * delta)

# Вспомогательная функция: создаёт сустав + цилиндр конечности внутри него
func _create_limb(joint_pos: Vector3, rad: float, len_h: float, col: Color) -> Node3D:
	var joint := Node3D.new()
	joint.position = joint_pos
	add_child(joint)

	var mesh := _make_cylinder(rad, rad, len_h, col)
	mesh.position = Vector3(0, -len_h * 0.5, 0) # Сдвигаем вниз ровно на половину длины!
	joint.add_child(mesh)
	return joint

func _make_cylinder(top_r: float, bot_r: float, h: float, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bot_r
	cyl.height = h
	m.mesh = cyl
	m.material_override = _make_color(col)
	return m

func _make_color(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	return mat
