extends Node3D

var travel_direction := 1.0
var cruise_speed := 7.0
var lane_x := 0.0

func _ready() -> void:
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.85, 0.62, 3.8)
    body.mesh = body_mesh
    body.position.y = 0.58
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color(0.18 + randf() * 0.72, 0.12 + randf() * 0.65, 0.16 + randf() * 0.72)
    paint.metallic = 0.28
    paint.roughness = 0.38
    body.material_override = paint
    add_child(body)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.48, 0.62, 1.72)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.12, -0.18)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.055, 0.12, 0.17)
    glass.metallic = 0.35
    glass.roughness = 0.2
    cabin.material_override = glass
    add_child(cabin)

    for x in [-0.94, 0.94]:
        for z in [-1.22, 1.22]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.31
            wheel_mesh.bottom_radius = 0.31
            wheel_mesh.height = 0.18
            wheel.mesh = wheel_mesh
            wheel.rotation.z = PI / 2.0
            wheel.position = Vector3(x, 0.32, z)
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.025, 0.025, 0.03)
            wheel.material_override = rubber
            add_child(wheel)

    for x in [-0.58, 0.58]:
        _lamp(Vector3(x, 0.66, -1.94), Color(1.0, 0.88, 0.62))
        _lamp(Vector3(x, 0.66, 1.94), Color(0.9, 0.08, 0.045))

func _lamp(pos: Vector3, color: Color) -> void:
    var lamp := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.34, 0.16, 0.06)
    lamp.mesh = mesh
    lamp.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 0.65
    lamp.material_override = mat
    add_child(lamp)

func _process(delta: float) -> void:
    position.z += travel_direction * cruise_speed * delta
    if position.z > 116.0:
        position.z = -116.0
    elif position.z < -116.0:
        position.z = 116.0
