[gd_scene load_steps=12 format=3]

[ext_resource type="Script" path="res://gorilla_player.gd" id="1_player"]

[sub_resource type="GDScript" id="GDScript_xr"]
script/source = "extends Node3D

func _ready() -> void:
	var xr := XRServer.find_interface(\"OpenXR\")
	if xr and xr.is_initialized():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().use_xr = true
	else:
		push_error(\"OpenXR failed to initialize.\")
"

[sub_resource type="ProceduralSkyMaterial" id="SkyMat"]
sky_top_color = Color(0.2, 0.45, 0.9, 1)
sky_horizon_color = Color(0.65, 0.8, 0.95, 1)
ground_bottom_color = Color(0.2, 0.3, 0.2, 1)
ground_horizon_color = Color(0.65, 0.8, 0.95, 1)

[sub_resource type="Sky" id="Sky_blue"]
sky_material = SubResource("SkyMat")

[sub_resource type="Environment" id="Env"]
background_mode = 2
sky = SubResource("Sky_blue")
ambient_light_source = 3
ambient_light_energy = 0.8

[sub_resource type="StandardMaterial3D" id="Mat_grass"]
albedo_color = Color(0.2, 0.55, 0.2, 1)
roughness = 1.0

[sub_resource type="BoxMesh" id="Mesh_floor"]
material = SubResource("Mat_grass")
size = Vector3(40, 1, 40)

[sub_resource type="BoxShape3D" id="Shape_floor"]
size = Vector3(40, 1, 40)

[sub_resource type="StandardMaterial3D" id="Mat_bark"]
albedo_color = Color(0.4, 0.23, 0.1, 1)
roughness = 1.0

[sub_resource type="CylinderMesh" id="Mesh_trunk"]
material = SubResource("Mat_bark")
top_radius = 0.35
bottom_radius = 0.35
height = 5.0
radial_segments = 24

[sub_resource type="CylinderShape3D" id="Shape_trunk"]
radius = 0.35
height = 5.0

[node name="Main" type="Node3D"]
script = SubResource("GDScript_xr")

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Env")

[node name="Sun" type="DirectionalLight3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 0.642788, 0.766044, 0, -0.766044, 0.642788, 0, 10, 0)
light_energy = 1.1
shadow_enabled = true

[node name="Floor" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.5, 0)

[node name="Mesh" type="MeshInstance3D" parent="Floor"]
mesh = SubResource("Mesh_floor")

[node name="Collision" type="CollisionShape3D" parent="Floor"]
shape = SubResource("Shape_floor")

[node name="Tree1" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 2.5, -3)

[node name="Mesh" type="MeshInstance3D" parent="Tree1"]
mesh = SubResource("Mesh_trunk")

[node name="Collision" type="CollisionShape3D" parent="Tree1"]
shape = SubResource("Shape_trunk")

[node name="Tree2" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 2.9, 2.5, -0.9)

[node name="Mesh" type="MeshInstance3D" parent="Tree2"]
mesh = SubResource("Mesh_trunk")

[node name="Collision" type="CollisionShape3D" parent="Tree2"]
shape = SubResource("Shape_trunk")

[node name="Tree3" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 1.8, 2.5, 2.6)

[node name="Mesh" type="MeshInstance3D" parent="Tree3"]
mesh = SubResource("Mesh_trunk")

[node name="Collision" type="CollisionShape3D" parent="Tree3"]
shape = SubResource("Shape_trunk")

[node name="Tree4" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -2.2, 2.5, 2.4)

[node name="Mesh" type="MeshInstance3D" parent="Tree4"]
mesh = SubResource("Mesh_trunk")

[node name="Collision" type="CollisionShape3D" parent="Tree4"]
shape = SubResource("Shape_trunk")

[node name="Tree5" type="StaticBody3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -3, 2.5, -1.2)

[node name="Mesh" type="MeshInstance3D" parent="Tree5"]
mesh = SubResource("Mesh_trunk")

[node name="Collision" type="CollisionShape3D" parent="Tree5"]
shape = SubResource("Shape_trunk")

[node name="Player" type="CharacterBody3D" parent="."]
script = ExtResource("1_player")

[node name="XROrigin3D" type="XROrigin3D" parent="Player"]
current = true

[node name="XRCamera3D" type="XRCamera3D" parent="Player/XROrigin3D"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.5, 0)
current = true

[node name="LeftController" type="XRController3D" parent="Player/XROrigin3D"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -0.3, 1, -0.3)
tracker = &"left_hand"
pose = &"grip"

[node name="RightController" type="XRController3D" parent="Player/XROrigin3D"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.3, 1, -0.3)
tracker = &"right_hand"
pose = &"grip"

[node name="BodyShape" type="CollisionShape3D" parent="Player"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.75, 0)
