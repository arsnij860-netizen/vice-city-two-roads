extends Node3D

var target: Node3D
var alert_level := 0
var patrol_direction := 1.0
var patrol_speed := 5.5
var siren_timer := 0.0
var siren_red := true
var red_lamp: MeshInstance3D
var blue_lamp: MeshInstance3D
var body_mesh: MeshInstance3D

func _ready() -> void:
    body_mesh = _make_box("Police cruiser body", Vector3(1.9,0.65,3.9), Vector3(0,0.58,0), Color(0.88,0.9,0.92))
    _make_box("Black hood", Vector3(1.91,0.16,1.05), Vector3(0,0.94,-1.35), Color(0.035,0.045,0.065))
    _make_box("Cabin glass", Vector3(1.48,0.62,1.8), Vector3(0,1.14,-0.15), Color(0.045,0.12,0.17))
    red_lamp = _make_box("Red siren", Vector3(0.42,0.16,0.22), Vector3(-0.3,1.55,-0.12), Color(1.0,0.04,0.03))
    blue_lamp = _make_box("Blue siren", Vector3(0.42,0.16,0.22), Vector3(0.3,1.55,-0.12), Color(0.02,0.2,1.0))
    for x in [-0.58,0.58]:
        _make_box("Headlight", Vector3(0.34,0.16,0.06), Vector3(x,0.68,-1.98), Color(1.0,0.92,0.68))
    _set_siren(false)

func _make_box(label: String, dimensions: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.38
    if label == "Red siren" or label == "Blue siren":
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 1.2
    node.material_override = mat
    add_child(node)
    return node

func set_alert(level: int, player_target: Node3D) -> void:
    alert_level = level
    target = player_target

func _set_siren(red_active: bool) -> void:
    if red_lamp:
        red_lamp.visible = red_active
    if blue_lamp:
        blue_lamp.visible = not red_active

func _process(delta: float) -> void:
    siren_timer += delta
    if siren_timer >= 0.22:
        siren_timer = 0.0
        siren_red = not siren_red
        _set_siren(siren_red)
    if alert_level > 0 and is_instance_valid(target):
        var offset := target.global_position - global_position
        offset.y = 0.0
        if offset.length() > 2.8:
            var direction := offset.normalized()
            global_position += direction * (patrol_speed + float(alert_level) * 1.5) * delta
            rotation.y = lerp_angle(rotation.y, atan2(-direction.x,-direction.z), delta * 2.2)
    else:
        global_position.z += patrol_direction * patrol_speed * 0.45 * delta
        if global_position.z > 112.0:
            global_position.z = -112.0
        elif global_position.z < -112.0:
            global_position.z = 112.0
