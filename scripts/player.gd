extends CharacterBody3D

const WALK_SPEED := 5.0
const RUN_SPEED := 8.0
const TURN_SPEED := 2.4
const GRAVITY := 20.0
var touch := {"forward": false, "back": false, "left": false, "right": false, "run": false, "jump": false, "interact": false}
var body_mesh: MeshInstance3D
var camera_pivot: Node3D
var camera: Camera3D
var look_yaw := 0.0
var look_pitch := -0.18
var swim_area := false
var interact_pending := false
var stick_vector := Vector2.ZERO

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.75
    collision.shape = capsule
    collision.position.y = 0.88
    add_child(collision)
    body_mesh = MeshInstance3D.new()
    var torso := CapsuleMesh.new()
    torso.radius = 0.29
    torso.height = 0.92
    body_mesh.mesh = torso
    body_mesh.position = Vector3(0, 1.08, 0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.16, 0.28, 0.42)
    mat.roughness = 0.88
    body_mesh.material_override = mat
    add_child(body_mesh)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.position = Vector3(0, 1.72, 0)
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.48, 0.34)
    head.material_override = skin
    add_child(head)
    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.225
    hair_mesh.height = 0.25
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 1.88, 0)
    var hair_mat := StandardMaterial3D.new()
    hair_mat.albedo_color = Color(0.12, 0.075, 0.045)
    hair.material_override = hair_mat
    add_child(hair)
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.115
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.position = Vector3(side * 0.37, 1.05, 0)
        arm.rotation.z = side * -0.12
        arm.material_override = mat
        add_child(arm)
        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.145
        leg_mesh.height = 0.78
        leg.mesh = leg_mesh
        leg.position = Vector3(side * 0.16, 0.43, 0)
        var pants := StandardMaterial3D.new()
        pants.albedo_color = Color(0.12, 0.16, 0.22)
        leg.material_override = pants
        add_child(leg)
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.25, 0.13, 0.38)
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(side * 0.16, 0.09, -0.06)
        var shoe_mat := StandardMaterial3D.new()
        shoe_mat.albedo_color = Color(0.88, 0.86, 0.8)
        shoe.material_override = shoe_mat
        add_child(shoe)
    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.45
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.1, 5.5)
    camera.current = true
    camera_pivot.add_child(camera)
    _update_camera()

func set_stick_vector(v: Vector2) -> void:
    stick_vector = v.limit_length(1.0)

func set_touch_action(action: String, pressed: bool) -> void:
    if action == "switch" and pressed:
        get_parent().switch_hero()
    elif action == "interact" and pressed:
        interact_pending = true
        touch[action] = pressed
    elif touch.has(action):
        touch[action] = pressed

func consume_interact() -> bool:
    var result := interact_pending
    interact_pending = false
    return result

func set_hero_color(color: Color) -> void:
    if body_mesh and body_mesh.material_override:
        body_mesh.material_override.albedo_color = color

func _input(event: InputEvent) -> void:
    if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
        look_yaw -= event.relative.x * 0.004
        look_pitch = clampf(look_pitch - event.relative.y * 0.003, -0.65, 0.25)
        _update_camera()
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        look_yaw -= event.relative.x * 0.004
        look_pitch = clampf(look_pitch - event.relative.y * 0.003, -0.65, 0.25)
        _update_camera()

func _update_camera() -> void:
    if camera_pivot:
        camera_pivot.rotation.y = look_yaw
        camera.rotation.x = look_pitch

func _physics_process(delta: float) -> void:
    var move_input := stick_vector
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move_input.y = -1.0
    elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move_input.y = 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move_input.x = 1.0
    elif Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move_input.x = -1.0
    var direction := Vector3.ZERO
    if move_input.length() > 0.08:
        direction = (camera_pivot.global_transform.basis * Vector3(move_input.x, 0.0, move_input.y)).normalized()
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(TURN_SPEED * delta * 2.0, 1.0))
    var speed := RUN_SPEED if touch["run"] or Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
    if swim_area:
        speed *= 0.58
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= (8.0 if swim_area else GRAVITY) * delta
    elif touch["jump"] or Input.is_key_pressed(KEY_SPACE):
        velocity.y = 5.8 if not swim_area else 3.2
    else:
        velocity.y = -0.15
    move_and_slide()
