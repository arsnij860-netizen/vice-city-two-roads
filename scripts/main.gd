extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D
var active_hero := 0
var hero_names := ["JASON", "LUCIA"]
var hero_colors := [Color(0.16, 0.28, 0.42), Color(0.55, 0.18, 0.22)]
var hud: CanvasLayer
var status_label: Label

func _ready() -> void:
    _build_world()
    _spawn_player()
    _build_hud()
    _set_hero(0)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.78, 0.86)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.2
    add_child(sun)

    _box("Road", Vector3(0, -0.15, 0), Vector3(100, 0.3, 100), Color(0.12, 0.14, 0.16))
    _box("Central avenue", Vector3(0, 0.02, 0), Vector3(12, 0.05, 100), Color(0.2, 0.21, 0.22))
    _box("Cross street", Vector3(0, 0.03, 0), Vector3(100, 0.06, 10), Color(0.2, 0.21, 0.22))
    for x in [-42, -27, -13, 14, 29, 43]:
        for z in [-42, -25, 25, 42]:
            var h := float(8 + int(abs(x + z)) % 13)
            var colors := [Color(0.83,0.66,0.48), Color(0.82,0.78,0.65), Color(0.55,0.68,0.7)]
            _box("Apartment block", Vector3(x, h/2.0, z), Vector3(9, h, 9), colors[int(abs(x*z)) % 3])
            _box("Roof", Vector3(x, h + 0.15, z), Vector3(9.3, 0.3, 9.3), Color(0.3,0.32,0.34))
    for z in range(-44, 45, 12):
        _box("Palm trunk", Vector3(-8, 2.2, z), Vector3(0.45, 4.4, 0.45), Color(0.38,0.24,0.12))
        _box("Palm crown", Vector3(-8, 4.7, z), Vector3(3.2, 0.35, 3.2), Color(0.12,0.35,0.2))
    _box("Beachfront", Vector3(48, -0.02, 0), Vector3(4, 0.08, 100), Color(0.78,0.68,0.48))
    _box("Ocean", Vector3(58, -0.3, 0), Vector3(16, 0.2, 100), Color(0.08,0.42,0.62))
    for z in range(-45, 46, 8):
        _box("Lane marking", Vector3(0, 0.08, z), Vector3(0.18, 0.03, 3), Color(0.9,0.85,0.62))
    _make_car(Vector3(5, 0.55, -8), Color(0.7,0.12,0.1))
    _make_car(Vector3(-5, 0.55, 13), Color(0.12,0.28,0.65))
    _make_car(Vector3(4, 0.55, 25), Color(0.75,0.68,0.2))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.85
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_car(pos: Vector3, color: Color) -> void:
    _box("Parked car body", pos, Vector3(2.2, 0.8, 4.2), color)
    _box("Car cabin", pos + Vector3(0, 0.65, -0.2), Vector3(1.7, 0.65, 2.0), Color(0.12,0.16,0.19))

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    add_child(player)
    player.position = Vector3(0, 1.2, 5)
    var pivot := Node3D.new()
    pivot.position = Vector3(0, 1.5, 0)
    player.add_child(pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.2, 6.5)
    camera.rotation_degrees.x = -12
    camera.current = true
    pivot.add_child(camera)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := ColorRect.new()
    panel.color = Color(0.02,0.04,0.06,0.72)
    panel.position = Vector2(18, 16)
    panel.size = Vector2(330, 88)
    hud.add_child(panel)
    status_label = Label.new()
    status_label.position = Vector2(32, 22)
    status_label.add_theme_font_size_override("font_size", 25)
    hud.add_child(status_label)
    var mission := Label.new()
    mission.position = Vector2(32, 57)
    mission.text = "MISSION 01  •  Explore the neighborhood"
    mission.add_theme_font_size_override("font_size", 15)
    hud.add_child(mission)
    _add_button("↑", Vector2(105, -150), "forward")
    _add_button("↓", Vector2(105, -65), "back")
    _add_button("←", Vector2(18, -105), "left")
    _add_button("→", Vector2(192, -105), "right")
    _add_button("RUN", Vector2(-190, -150), "run")
    _add_button("SWITCH", Vector2(-190, -75), "switch")

func _add_button(caption: String, offset: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(76, 64)
    b.anchor_left = 1.0 if offset.x < 0 else 0.0
    b.anchor_right = 1.0 if offset.x < 0 else 0.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_right = offset.x + 76
    b.offset_top = offset.y
    b.offset_bottom = offset.y + 64
    b.add_theme_font_size_override("font_size", 20)
    b.button_down.connect(func(): player.set_touch_action(action, true))
    b.button_up.connect(func(): player.set_touch_action(action, false))
    hud.add_child(b)

func _set_hero(index: int) -> void:
    active_hero = index
    player.set_hero_color(hero_colors[index])
    status_label.text = "%s  |  $2,500" % hero_names[index]

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
        _set_hero(1 - active_hero)

func switch_hero() -> void:
    _set_hero(1 - active_hero)
