extends CharacterBody3D
## gorilla_player.gd (Godot 4.3, Meta Quest)
## Attach to a CharacterBody3D. Missing XR and collision nodes are created automatically.
## Climbable surfaces must be StaticBody3D nodes (CSG and GridMap collision are ignored).

# --- Tuning ---
@export var push_force_multiplier: float = 1.15   # Raise for higher and longer jumps
@export var gravity: float = 9.8
@export var max_hand_speed: float = 7.0           # Speed limit while a hand is planted
@export var max_jump_speed: float = 8.0           # Speed limit for launches
@export var max_fall_speed: float = 20.0
@export var clamp_smoothing: float = 30.0         # How fast excess speed is removed (m/s^2)
@export var air_drag: float = 0.1
@export var hand_radius: float = 0.07
@export var release_distance: float = 0.015       # Lift this far off a surface to let go
@export var max_arm_stretch: float = 0.5          # Grip breaks beyond this distance
@export var velocity_samples: int = 6             # Frames averaged for jump velocity
@export_flags_3d_physics var surface_mask: int = 1


class Hand:
	var controller: XRController3D
	var position: Vector3                         # Collision-resolved world position
	var normal: Vector3 = Vector3.UP
	var surface: StaticBody3D
	var surface_local: Vector3                    # Anchor in the surface's local space
	var gripping: bool = false
	var initialized: bool = false


var _origin: XROrigin3D
var _camera: XRCamera3D
var _body_shape: CollisionShape3D
var _hands: Array[Hand] = []
var _hand_shape := SphereShape3D.new()
var _history: Array[Vector3] = []
var _was_gripping := false


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_hand_shape.radius = hand_radius
	_setup_rig()
	_setup_xr()


func _setup_rig() -> void:
	_origin = get_node_or_null("XROrigin3D") as XROrigin3D
	if _origin == null:
		_origin = XROrigin3D.new()
		_origin.name = "XROrigin3D"
		add_child(_origin)
	_origin.current = true

	_camera = _origin.get_node_or_null("XRCamera3D") as XRCamera3D
	if _camera == null:
		_camera = XRCamera3D.new()
		_camera.name = "XRCamera3D"
		_camera.position.y = 1.5
		_origin.add_child(_camera)
	_camera.current = true

	_add_hand("LeftController", &"left_hand")
	_add_hand("RightController", &"right_hand")

	_body_shape = get_node_or_null("BodyShape") as CollisionShape3D
	if _body_shape == null:
		_body_shape = CollisionShape3D.new()
		_body_shape.name = "BodyShape"
		add_child(_body_shape)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.2
	capsule.height = 1.5
	_body_shape.shape = capsule
	_body_shape.position.y = 0.75


func _add_hand(node_name: String, tracker_name: StringName) -> void:
	var controller := _origin.get_node_or_null(node_name) as XRController3D
	if controller == null:
		controller = XRController3D.new()
		controller.name = node_name
		_origin.add_child(controller)
	controller.tracker = tracker_name
	controller.pose = &"grip"

	# Area3D holds the hand's sphere collider (usable for tagging or triggers)
	var area := Area3D.new()
	area.name = "HandArea"
	area.collision_layer = 0
	area.collision_mask = surface_mask
	var collider := CollisionShape3D.new()
	collider.shape = _hand_shape
	area.add_child(collider)
	controller.add_child(area)

	# Visible placeholder hand
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = hand_radius
	sphere.height = hand_radius * 2.0
	mesh_instance.mesh = sphere
	controller.add_child(mesh_instance)

	var hand := Hand.new()
	hand.controller = controller
	_hands.append(hand)


func _setup_xr() -> void:
	var xr := XRServer.find_interface("OpenXR")
	if xr and xr.is_initialized():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().use_xr = true
		Engine.physics_ticks_per_second = 72
	else:
		push_warning("OpenXR is not initialized.")


func _physics_process(delta: float) -> void:
	_update_body_shape()

	var correction := Vector3.ZERO
	var grip_count := 0
	for hand in _hands:
		_update_hand(hand)
		if hand.gripping:
			correction += hand.position - hand.controller.global_position
			grip_count += 1

	if grip_count > 0:
		_move_with_hands(correction / grip_count, delta)
	else:
		_move_airborne(delta)

	_was_gripping = grip_count > 0


func _update_body_shape() -> void:
	var head := to_local(_camera.global_position)
	var capsule := _body_shape.shape as CapsuleShape3D
	capsule.height = clampf(head.y, 0.5, 1.8)
	_body_shape.position = Vector3(head.x, capsule.height * 0.5, head.z)


func _update_hand(hand: Hand) -> void:
	if not hand.controller.get_has_tracking_data():
		hand.gripping = false
		hand.initialized = false
		return

	var target := hand.controller.global_position
	if not hand.initialized:
		# Sweep from the head so a hand cannot start on the far side of a wall
		hand.position = _camera.global_position
		hand.initialized = true

	if hand.gripping:
		if is_instance_valid(hand.surface):
			hand.position = hand.surface.to_global(hand.surface_local)
			var offset := target - hand.position
			if offset.dot(hand.normal) <= release_distance and offset.length() <= max_arm_stretch:
				return
		hand.gripping = false

	_sweep_hand(hand, target)


func _sweep_hand(hand: Hand, target: Vector3) -> void:
	var space := get_world_3d().direct_space_state
	var motion := target - hand.position
	var excluded: Array[RID] = [get_rid()]

	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _hand_shape
	query.collision_mask = surface_mask
	query.transform = Transform3D(Basis.IDENTITY, hand.position)
	query.motion = motion

	# Retry so that non-static bodies in the way are skipped
	for attempt in 4:
		query.exclude = excluded
		var result := space.cast_motion(query)
		if result.is_empty() or result[1] >= 1.0:
			break

		var rest_query := PhysicsShapeQueryParameters3D.new()
		rest_query.shape = _hand_shape
		rest_query.collision_mask = surface_mask
		rest_query.exclude = excluded
		rest_query.margin = 0.01
		rest_query.transform = Transform3D(Basis.IDENTITY, hand.position + motion * result[1])
		var info := space.get_rest_info(rest_query)
		if info.is_empty():
			break

		var collider: Object = instance_from_id(info["collider_id"])
		if collider is StaticBody3D:
			hand.position += motion * result[0]
			hand.normal = info["normal"]
			hand.surface = collider as StaticBody3D
			hand.surface_local = hand.surface.to_local(hand.position)
			hand.gripping = true
			return
		excluded.append(info["rid"])

	hand.position = target


func _move_with_hands(correction: Vector3, delta: float) -> void:
	velocity = (correction / delta).limit_length(max_hand_speed)
	move_and_slide()

	_history.append(get_real_velocity())
	while _history.size() > velocity_samples:
		_history.pop_front()


func _move_airborne(delta: float) -> void:
	if _was_gripping and not _history.is_empty():
		var average := Vector3.ZERO
		for sample in _history:
			average += sample
		velocity = (average / _history.size()) * push_force_multiplier
		_history.clear()

	velocity.y -= gravity * delta

	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal *= maxf(1.0 - air_drag * delta, 0.0)
	var speed := horizontal.length()
	if speed > max_jump_speed:
		horizontal = horizontal.normalized() * move_toward(speed, max_jump_speed, clamp_smoothing * delta)

	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if velocity.y > max_jump_speed:
		velocity.y = move_toward(velocity.y, max_jump_speed, clamp_smoothing * delta)
	velocity.y = maxf(velocity.y, -max_fall_speed)

	move_and_slide()
