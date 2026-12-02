extends Node3D

func _ready () -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees =Vector3(-45.0,35.0,0.0)
	sun.light_color = Color(0.65,0.72,0.85)
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	add_child(sun)
	
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08,0.09,0.12)
	
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.15,0.17,0.22)
	
	env.fog_enabled = true
	env.fog_light_color = Color(0.10,0.12,0.16)
	env.fog_density = 0.035
	
	world_env.environment = env
	add_child(world_env)
