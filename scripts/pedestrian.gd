extends CharacterBody3D

var direction := Vector3.FORWARD
var timer := 0.0
var speed := 1.05
var home_x := 0.0
var home_z := 0.0

func _ready() -> void:
    home_x = position.x
    home_z = position.z
    var shape := CapsuleShape3D.new()
    shape.radius = 0.3
    shape.height = 1.55
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.78
    add_child(collision)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.3
    capsule.height = 1.55
    mesh.mesh = capsule
    mesh.position.y = 0.78
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2 + randf() * 0.6, 0.2 + randf() * 0.5, 0.25 + randf() * 0.5)
    mesh.material_override = mat
    add_child(mesh)
    _choose_direction()

func _choose_direction() -> void:
    var angle := PI / 2.0 if randf() < 0.5 else -PI / 2.0
    direction = Vector3(sin(angle), 0.0, cos(angle))

func _physics_process(delta: float) -> void:
    timer -= delta
    if timer <= 0.0:
        timer = randf_range(2.0, 5.0)
        _choose_direction()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()
    if absf(position.x - home_x) > 2.8 or absf(position.z - home_z) > 8.0:
        direction = Vector3(0.0, 0.0, signf(home_z - position.z))
    if get_slide_collision_count() > 0:
        _choose_direction()
