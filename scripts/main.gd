extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const NPC_SCRIPT = preload("res://scripts/pedestrian.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_vehicle.gd")
const POLICE_SCRIPT = preload("res://scripts/police_car.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/joystick.gd")
const MINIMAP_SCRIPT = preload("res://scripts/minimap.gd")
var player: CharacterBody3D
var active_hero := 0
var hero_names := ["JASON", "LUCIA"]
var hero_colors := [Color(0.16, 0.28, 0.42), Color(0.62, 0.2, 0.28)]
var hud: CanvasLayer
var status_label: Label
var mission_label: Label
var vehicles: Array[CharacterBody3D] = []
var police_cars: Array[Node3D] = []
var active_vehicle: CharacterBody3D
var wanted_level := 0
var money := 2500
var clock_minutes := 17 * 60 + 30
var clock_timer := 0.0
var day_label: Label
var joystick: Control
var city_seed := 731

func _ready() -> void:
    randomize()
    _build_world()
    _spawn_player()
    _build_hud()
    _set_hero(0)
    _update_status()

func _process(delta: float) -> void:
    clock_timer += delta
    if clock_timer >= 5.0:
        clock_timer = 0.0
        clock_minutes = (clock_minutes + 1) % 1440
        if day_label:
            day_label.text = "%02d:%02d" % [clock_minutes / 60, clock_minutes % 60]
    if player and joystick:
        player.set_stick_vector(joystick.get_vector())
    if player and player.consume_interact():
        if active_vehicle:
            _exit_vehicle()
        else:
            _enter_nearest_vehicle()
    if active_vehicle and player:
        player.global_position = active_vehicle.global_position + Vector3(0, 0.3, 0)
        var stick := joystick.get_vector() if joystick else Vector2.ZERO
        var forward_value := -stick.y
        var steer_value := stick.x
        if Input.is_key_pressed(KEY_W): forward_value = 1.0
        if Input.is_key_pressed(KEY_S): forward_value = -1.0
        if Input.is_key_pressed(KEY_A): steer_value = -1.0
        if Input.is_key_pressed(KEY_D): steer_value = 1.0
        active_vehicle.set_control(forward_value, steer_value)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.12, 0.20, 0.48)
    sky_material.sky_horizon_color = Color(1.0, 0.55, 0.36)
    sky_material.ground_bottom_color = Color(0.12, 0.13, 0.19)
    sky_material.ground_horizon_color = Color(0.72, 0.36, 0.29)
    sky_material.sun_angle_max = 25.0
    sky_material.use_debanding = true
    sky.sky_material = sky_material
    environment.sky = sky
    environment.background_color = Color(0.95, 0.48, 0.34)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(1.0, 0.68, 0.52)
    environment.ambient_light_energy = 0.85
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-18, -32, 0)
    sun.light_color = Color(1.0, 0.68, 0.48)
    sun.light_energy = 1.05
    sun.shadow_enabled = true
    add_child(sun)

    _box("World ground", Vector3(0, -0.3, 0), Vector3(270, 0.5, 270), Color(0.22, 0.36, 0.24))
    _build_roads_and_districts()
    _build_coast_and_port()
    _build_airport()
    _build_city_props()
    _build_vehicles()
    _build_traffic()
    _build_pedestrians()
    _build_safehouse()

func _build_roads_and_districts() -> void:
    for x in range(-108, 109, 36):
        _box("North south avenue", Vector3(x, -0.02, 0), Vector3(9, 0.12, 240), Color(0.16, 0.17, 0.18))
        for z in range(-110, 111, 12):
            _box("Road dash", Vector3(x, 0.055, z), Vector3(0.16, 0.025, 4.0), Color(0.9, 0.82, 0.58))
    for z in range(-108, 109, 36):
        _box("East west avenue", Vector3(0, -0.015, z), Vector3(240, 0.12, 9), Color(0.16, 0.17, 0.18))
        for x in range(-110, 111, 12):
            _box("Road dash", Vector3(x, 0.055, z), Vector3(4.0, 0.025, 0.16), Color(0.9, 0.82, 0.58))
    var palette := [Color(0.83,0.65,0.46), Color(0.82,0.77,0.63), Color(0.55,0.68,0.7), Color(0.74,0.48,0.4), Color(0.68,0.72,0.63)]
    for x in range(-90, 91, 18):
        for z in range(-90, 91, 18):
            if abs(x) % 36 < 8 or abs(z) % 36 < 8:
                continue
            if x > 54:
                continue
            var height := float(7 + ((abs(x * 7 + z * 3) % 19)))
            var width := float(10 + (abs(x + z * 2) % 5))
            var color: Color = palette[abs(x * 3 + z) % palette.size()]
            _box("City building", Vector3(x, height / 2.0, z), Vector3(width, height, 11), color)
            _box("Roof parapet", Vector3(x, height + 0.15, z), Vector3(width + 0.4, 0.3, 11.4), Color(0.28,0.3,0.32))
            _box("Shopfront", Vector3(x, 1.3, z - 5.56), Vector3(width * 0.72, 1.9, 0.08), Color(0.12,0.23,0.28))
            _box("Shop sign", Vector3(x, 2.55, z - 5.65), Vector3(width * 0.55, 0.42, 0.12), Color(0.95,0.62,0.22))
    _box("Downtown tower", Vector3(-20, 19, -20), Vector3(13, 38, 13), Color(0.42,0.53,0.58))
    _box("Downtown tower crown", Vector3(-20, 38.3, -20), Vector3(13.5, 0.6, 13.5), Color(0.12,0.18,0.23))
    _box("City park", Vector3(18, 0.02, 18), Vector3(23, 0.12, 23), Color(0.18,0.42,0.23))
    for p in [Vector3(10,0,10),Vector3(25,0,10),Vector3(10,0,25),Vector3(25,0,25)]:
        _palm(p)

func _build_coast_and_port() -> void:
    _box("Beach sand", Vector3(104, -0.02, 0), Vector3(22, 0.12, 250), Color(0.78,0.68,0.48))
    _water_area(Vector3(124, -0.18, 0), Vector3(22, 0.2, 270))
    _box("Harbor quay", Vector3(-78, 0.05, -100), Vector3(52, 1.0, 26), Color(0.42,0.43,0.42))
    for z in [-108, -96, -84]:
        _box("Port container", Vector3(-80, 2.0, z), Vector3(15, 4, 8), Color(0.72,0.25,0.12))
        _box("Port container", Vector3(-62, 2.0, z), Vector3(15, 4, 8), Color(0.12,0.32,0.58))
    _box("Pier", Vector3(90, 0.1, 55), Vector3(6,0.5,34), Color(0.4,0.3,0.2))
    _build_ferris_wheel()
    for z in range(42, 71, 8):
        _box("Pier post", Vector3(87, -0.8, z), Vector3(0.5,2.0,0.5), Color(0.3,0.22,0.14))

func _build_ferris_wheel() -> void:
    var center := Vector3(103, 7.0, -18.0)
    _box("Ferris wheel left support", center + Vector3(-3.0,-3.8,0), Vector3(0.55,8.0,0.55), Color(0.24,0.25,0.32))
    _box("Ferris wheel right support", center + Vector3(3.0,-3.8,0), Vector3(0.55,8.0,0.55), Color(0.24,0.25,0.32))
    var wheel := MeshInstance3D.new()
    var ring := TorusMesh.new()
    ring.inner_radius = 0.16
    ring.outer_radius = 5.2
    wheel.mesh = ring
    wheel.position = center
    wheel.rotation.x = PI / 2.0
    var ring_mat := StandardMaterial3D.new()
    ring_mat.albedo_color = Color(0.95,0.28,0.58)
    ring_mat.emission_enabled = true
    ring_mat.emission = Color(0.8,0.08,0.32)
    ring_mat.emission_energy_multiplier = 0.7
    wheel.material_override = ring_mat
    add_child(wheel)
    for i in range(8):
        var spoke := MeshInstance3D.new()
        var bar := BoxMesh.new()
        bar.size = Vector3(10.2,0.12,0.12)
        spoke.mesh = bar
        spoke.position = center
        spoke.rotation = Vector3(PI / 2.0, 0.0, float(i) * PI / 8.0)
        spoke.material_override = ring_mat
        add_child(spoke)
        var gondola := MeshInstance3D.new()
        var cabin := BoxMesh.new()
        cabin.size = Vector3(0.85,0.75,0.75)
        gondola.mesh = cabin
        var angle := float(i) * PI / 4.0
        gondola.position = center + Vector3(cos(angle) * 5.2, sin(angle) * 5.2, 0.0)
        var cabin_mat := StandardMaterial3D.new()
        cabin_mat.albedo_color = [Color(0.1,0.75,0.9),Color(1.0,0.45,0.12),Color(0.8,0.2,0.6),Color(0.95,0.8,0.2)][i % 4]
        gondola.material_override = cabin_mat
        add_child(gondola)
    _box("Ferris wheel axle", center, Vector3(0.9,0.9,1.0), Color(0.85,0.82,0.72))

func _build_airport() -> void:
    _box("Airport apron", Vector3(-65, 0.01, 93), Vector3(75, 0.15, 35), Color(0.25,0.27,0.28))
    _box("Runway", Vector3(-65, 0.02, 119), Vector3(105, 0.16, 13), Color(0.12,0.13,0.14))
    for x in range(-110, -15, 12):
        _box("Runway centerline", Vector3(x,0.12,119), Vector3(6,0.03,0.22), Color(0.92,0.92,0.85))
    _box("Airport terminal", Vector3(-65, 5, 73), Vector3(35,10,15), Color(0.68,0.72,0.72))
    _box("Terminal glass", Vector3(-65, 5, 65.35), Vector3(27,5,0.15), Color(0.12,0.34,0.43))
    _box("Hangar", Vector3(-105, 4, 78), Vector3(18,8,18), Color(0.68,0.67,0.58))

func _build_city_props() -> void:
    for z in range(-105, 106, 15):
        _palm(Vector3(7,0,z))
        _palm(Vector3(48,0,z))
    for p in [Vector3(-42,0,-42),Vector3(42,0,-42),Vector3(-42,0,42),Vector3(42,0,42)]:
        _box("Gas station canopy", p + Vector3(0,4,0), Vector3(13,0.5,9), Color(0.9,0.72,0.25))
        _box("Gas station shop", p + Vector3(0,1.8,6), Vector3(8,3.6,5), Color(0.78,0.75,0.65))
        for dx in [-3.5,3.5]:
            _box("Fuel pump", p + Vector3(dx,1.1,-1), Vector3(0.8,2.2,0.8), Color(0.85,0.86,0.82))
    _box("Supermarket", Vector3(58,3,28), Vector3(20,6,16), Color(0.78,0.72,0.58))
    _box("Restaurant", Vector3(58,2.5,-25), Vector3(16,5,12), Color(0.72,0.38,0.24))
    _box("VICE CITY neon sign", Vector3(58,5.45,-31.2), Vector3(10,0.7,0.18), Color(0.95,0.12,0.52))
    for z in range(-90, 91, 30):
        _box("Streetlight pole", Vector3(12,3.0,z), Vector3(0.16,6.0,0.16), Color(0.12,0.13,0.16))
        _box("Streetlight arm", Vector3(13.0,5.85,z), Vector3(2.0,0.12,0.12), Color(0.12,0.13,0.16))
        _box("Streetlight lamp", Vector3(14.0,5.78,z), Vector3(0.65,0.18,0.42), Color(1.0,0.78,0.48))
    for p in [Vector3(35,0,-55), Vector3(70,0,-55), Vector3(35,0,55), Vector3(70,0,55)]:
        _box("Palm planter", p, Vector3(2.0,0.35,2.0), Color(0.42,0.32,0.23))
        _palm(p + Vector3(0,0.2,0))

func _build_vehicles() -> void:
    var positions := [Vector3(0,0.1,-12),Vector3(36,0.1,-40),Vector3(-36,0.1,-75),Vector3(72,0.1,8),Vector3(-72,0.1,42),Vector3(0,0.1,78)]
    var colors := [Color(0.75,0.12,0.1),Color(0.1,0.25,0.68),Color(0.78,0.65,0.12),Color(0.18,0.48,0.34),Color(0.7,0.7,0.72),Color(0.42,0.18,0.5)]
    for i in range(positions.size()):
        var car := CharacterBody3D.new()
        car.set_script(VEHICLE_SCRIPT)
        car.position = positions[i]
        car.rotation.y = PI / 2.0 if i % 2 == 0 else 0.0
        add_child(car)
        var body := car.get_node_or_null("Body") as MeshInstance3D
        if body and body.material_override:
            body.material_override.albedo_color = colors[i]
        vehicles.append(car)


func _build_traffic() -> void:
    var lanes := [
        {"x": -2.2, "direction": 1.0, "z": -92.0},
        {"x": 2.2, "direction": -1.0, "z": -62.0},
        {"x": -2.2, "direction": 1.0, "z": -25.0},
        {"x": 2.2, "direction": -1.0, "z": 18.0},
        {"x": 33.8, "direction": 1.0, "z": -88.0},
        {"x": 38.2, "direction": -1.0, "z": -48.0},
        {"x": 33.8, "direction": 1.0, "z": 22.0},
        {"x": 38.2, "direction": -1.0, "z": 72.0}
    ]
    for lane in lanes:
        var traffic_car := Node3D.new()
        traffic_car.set_script(TRAFFIC_SCRIPT)
        traffic_car.position = Vector3(lane["x"], 0.0, lane["z"])
        traffic_car.set("travel_direction", lane["direction"])
        traffic_car.set("cruise_speed", randf_range(5.5, 9.0))
        add_child(traffic_car)

func _build_pedestrians() -> void:
    var sidewalk_spawns: Array[Vector3] = []
    for i in range(18):
        var side := -1.0 if i % 2 == 0 else 1.0
        var z := -8.0 - float(i / 2) * 8.0
        sidewalk_spawns.append(Vector3(side * 6.0, 0.2, z))
    for pos in sidewalk_spawns:
        var npc := CharacterBody3D.new()
        npc.set_script(NPC_SCRIPT)
        npc.position = pos
        add_child(npc)

func _build_safehouse() -> void:
    _box("Jason and Lucia safehouse", Vector3(76,2.2,0), Vector3(13,4.4,12), Color(0.74,0.58,0.42))
    _box("Safehouse door", Vector3(76,1.2,-6.1), Vector3(1.5,2.4,0.15), Color(0.22,0.12,0.08))


func _water_area(pos: Vector3, size: Vector3) -> void:
    var water := Area3D.new()
    water.name = "Ocean swimming area"
    water.position = pos
    water.collision_layer = 0
    water.collision_mask = 1
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    water.add_child(collision)
    var surface := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    surface.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.04,0.34,0.55,0.78)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.roughness = 0.25
    surface.material_override = mat
    water.add_child(surface)
    water.body_entered.connect(func(body: Node3D):
        if body is CharacterBody3D and body.has_method("set"):
            body.set("swim_area", true)
    )
    water.body_exited.connect(func(body: Node3D):
        if body is CharacterBody3D and body.has_method("set"):
            body.set("swim_area", false)
    )
    add_child(water)

func _palm(pos: Vector3) -> void:
    _box("Palm trunk", pos + Vector3(0,2.0,0), Vector3(0.38,4.0,0.38), Color(0.38,0.24,0.12))
    _box("Palm leaves", pos + Vector3(0,4.2,0), Vector3(3.0,0.3,3.0), Color(0.1,0.34,0.18))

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
    mat.roughness = 0.82
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    add_child(player)
    player.position = Vector3(0, 1.2, 5)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var minimap := Control.new()
    minimap.name = "Vice City minimap"
    minimap.set_script(MINIMAP_SCRIPT)
    minimap.position = Vector2(18, 18)
    minimap.size = Vector2(184, 184)
    hud.add_child(minimap)
    status_label = Label.new()
    status_label.position = Vector2(900, 18)
    status_label.size = Vector2(350, 42)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    status_label.add_theme_font_size_override("font_size", 25)
    status_label.add_theme_color_override("font_color", Color(0.25,1.0,0.62))
    hud.add_child(status_label)
    day_label = Label.new()
    day_label.position = Vector2(1050, 62)
    day_label.size = Vector2(200, 32)
    day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    day_label.text = "17:30  |  SUNSET"
    day_label.add_theme_font_size_override("font_size", 21)
    day_label.add_theme_color_override("font_color", Color(1.0,0.95,0.85))
    hud.add_child(day_label)
    mission_label = Label.new()
    mission_label.position = Vector2(420, 20)
    mission_label.size = Vector2(440, 34)
    mission_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    mission_label.text = "VICE CITY  |  Explore the city"
    mission_label.add_theme_font_size_override("font_size", 18)
    mission_label.add_theme_color_override("font_color", Color(1.0,0.82,0.72))
    hud.add_child(mission_label)
    joystick = Control.new()
    joystick.name = "Circular movement joystick"
    joystick.set_script(JOYSTICK_SCRIPT)
    joystick.anchor_left = 0.0
    joystick.anchor_right = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 28
    joystick.offset_right = 248
    joystick.offset_top = -248
    joystick.offset_bottom = -28
    joystick.mouse_filter = Control.MOUSE_FILTER_STOP
    hud.add_child(joystick)
    _add_button("RUN", Vector2(-250,-164), "run")
    _add_button("JUMP", Vector2(-150,-164), "jump")
    _add_button("USE / CAR", Vector2(-250,-88), "interact")
    _add_button("SWITCH", Vector2(-150,-88), "switch")

func _add_button(caption: String, offset: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(88, 66)
    b.anchor_left = 1.0 if offset.x < 0 else 0.0
    b.anchor_right = 1.0 if offset.x < 0 else 0.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_right = offset.x + 88
    b.offset_top = offset.y
    b.offset_bottom = offset.y + 66
    b.add_theme_font_size_override("font_size", 17)
    b.button_down.connect(func(): player.set_touch_action(action, true))
    b.button_up.connect(func(): player.set_touch_action(action, false))
    hud.add_child(b)

func _set_hero(index: int) -> void:
    active_hero = index
    player.set_hero_color(hero_colors[index])
    _update_status()

func _update_status() -> void:
    if status_label:
        var stars := "★".repeat(wanted_level) + "☆".repeat(6 - wanted_level)
        status_label.text = "$%d   %s   %s" % [money, hero_names[active_hero], stars]

func _enter_nearest_vehicle() -> void:
    var nearest: CharacterBody3D
    var best := 2.8
    for car in vehicles:
        var d := player.global_position.distance_to(car.global_position)
        if d < best:
            best = d
            nearest = car
    if nearest:
        active_vehicle = nearest
        player.visible = false
        player.set_physics_process(false)
        mission_label.text = "DRIVING  |  Move the circular joystick to drive and turn"

func _exit_vehicle() -> void:
    if not active_vehicle:
        return
    player.global_position = active_vehicle.global_position + active_vehicle.global_transform.basis.x * 2.2 + Vector3(0,0.3,0)
    active_vehicle.set_control(0.0,0.0)
    active_vehicle = null
    player.visible = true
    player.set_physics_process(true)
    mission_label.text = "MISSION 01  |  Explore Vice City"

func _set_wanted(value: int) -> void:
    wanted_level = clampi(value,0,6)
    _update_status()

func switch_hero() -> void:
    _set_hero(1 - active_hero)

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_TAB:
            switch_hero()
        elif event.keycode == KEY_E:
            if active_vehicle: _exit_vehicle()
            else: _enter_nearest_vehicle()
