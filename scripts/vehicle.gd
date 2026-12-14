extends CharacterBody3D

var throttle := 0.0
var steering := 0.0
var speed := 0.0
const MAX_SPEED := 25.0
const REVERSE_SPEED := 8.0
const ACCELERATION := 12.0
const BRAKING := 20.0
const GRAVITY := 22.0

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.0, 1.15, 4.1)
    collision.shape = shape
    collision.position.y = 0.65
    add_child(collision)
    _mesh_box("Body", Vector3(0, 0.55, 0), Vector3(2.0, 0.65, 4.0), Color(0.7, 0.12, 0.1))
    _mesh_box("Cabin", Vector3(0, 1.12, -0.2), Vector3(1.55, 0.65, 1.9), Color(0.1, 0.17, 0.2))
    for x in [-0.95, 0.95]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.34
            mesh.bottom_radius = 0.34
            mesh.height = 0.22
            wheel.mesh = mesh
            wheel.rotation.z = PI / 2.0
            wheel.position = Vector3(x, 0.32, z)
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.035, 0.035, 0.04)
            wheel.material_override = mat
            add_child(wheel)

func _mesh_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = 0.25
    mesh_instance.material_override = mat
    add_child(mesh_instance)

func set_control(forward_value: float, steer_value: float) -> void:
    throttle = clampf(forward_value, -1.0, 1.0)
    steering = clampf(steer_value, -1.0, 1.0)

func _physics_process(delta: float) -> void:
    var target := MAX_SPEED if throttle > 0.0 else -REVERSE_SPEED
    if absf(throttle) < 0.05:
        speed = move_toward(speed, 0.0, BRAKING * delta)
    else:
        speed = move_toward(speed, target, ACCELERATION * delta)
    var turn_factor := clampf(absf(speed) / 5.0, 0.0, 1.0)
    rotate_y(-steering * 1.45 * turn_factor * delta * signf(speed if absf(speed) > 0.1 else 1.0))
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    else:
        velocity.y = -0.2
    move_and_slide()
    speed *= 1.0 - minf(get_slide_collision_count() * 0.12, 0.5)
