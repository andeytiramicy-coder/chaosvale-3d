extends Node3D

var chunk_size: float = 16.0
var chunks: Dictionary = {}
var player: CharacterBody3D

func _process(_delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player")
		if not player:
			return
	
	var px :=int(floor(player.position.x / chunk_size))
	var	pz :=int(floor(player.position.z / chunk_size))
	
	for x in range(px-2, px+3):
		for z in range (pz-2, pz+3):
			var coord := Vector2i(x,z)
			if not chunks.has(coord):
				chunks[coord] = _create_chunk(coord)
				
	for coord in chunks.keys():
		if abs(coord.x - px) >2 or abs(coord.y - pz) > 2:
			chunks[coord].queue_free()
			chunks.erase(coord)
					
func _create_chunk(coord:Vector2i) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = Vector3(coord.x * chunk_size + chunk_size*0.5,0.0,coord.y * chunk_size + chunk_size*0.5)
	
	var mesh_inst := MeshInstance3D.new()
	var plane  := PlaneMesh.new()
	plane.size = Vector2(chunk_size, chunk_size)
	mesh_inst.mesh =plane
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2,0.45,0.22) if (coord.x+coord.y) % 2 ==0 else Color (0.23,0.49,0.25)
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)
	
	var col:= CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(chunk_size, 0.2 , chunk_size)
	col.shape = box
	col.position = Vector3(0.0, -0.1, 0.0)
	body.add_child(col)
	
	add_child(body)
	return body
	
