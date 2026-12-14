extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const TURN_SPEED := 2.3
var gravity := 18.0
var touch := {"forward": false, "back": false, "left": false, "right": false, "run": false}
var body_mesh: MeshInstance3D

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collision.shape = capsule
    add_child(collision)
    body_mesh = MeshInstance3D.new()
    var capsule_mesh := CapsuleMesh.new()
    capsule_mesh.radius = 0.42
    capsule_mesh.height = 1.8
    body_mesh.mesh = capsule_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.16,0.28,0.42)
    body_mesh.material_override = mat
    add_child(body_mesh)

func set_touch_action(action: String, pressed: bool) -> void:
    if action == "switch" and pressed:
        get_parent().switch_hero()
    elif touch.has(action):
        touch[action] = pressed

func set_hero_color(color: Color) -> void:
    if body_mesh and body_mesh.material_override:
        body_mesh.material_override.albedo_color = color

func _physics_process(delta: float) -> void:
    var forward := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
    var side := float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)) - float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
    forward += float(touch["forward"]) - float(touch["back"])
    side += float(touch["left"]) - float(touch["right"])
    if abs(side) > 0.01:
        rotate_y(side * TURN_SPEED * delta)
    var direction := -global_transform.basis.z
    var speed := RUN_SPEED if touch["run"] or Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
    velocity.x = direction.x * forward * speed
    velocity.z = direction.z * forward * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.1
    move_and_slide()
