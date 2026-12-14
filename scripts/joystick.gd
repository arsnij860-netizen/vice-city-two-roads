extends Control

var value := Vector2.ZERO
var active_touch := -1
var mouse_active := false

func _ready() -> void:
    custom_minimum_size = Vector2(220, 220)
    queue_redraw()

func get_vector() -> Vector2:
    return value

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and active_touch == -1:
            active_touch = event.index
            _update_from_position(event.position)
            accept_event()
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            value = Vector2.ZERO
            queue_redraw()
            accept_event()
    elif event is InputEventScreenDrag and event.index == active_touch:
        _update_from_position(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        mouse_active = event.pressed
        if mouse_active:
            _update_from_position(event.position)
        else:
            value = Vector2.ZERO
            queue_redraw()
        accept_event()
    elif event is InputEventMouseMotion and mouse_active:
        _update_from_position(event.position)
        accept_event()

func _update_from_position(pos: Vector2) -> void:
    var center := size * 0.5
    var radius := minf(size.x, size.y) * 0.38
    var offset := pos - center
    value = (offset / radius).limit_length(1.0)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    var radius := minf(size.x, size.y) * 0.38
    draw_circle(center, radius + 12.0, Color(0.02, 0.04, 0.06, 0.38))
    draw_circle(center, radius, Color(0.12, 0.16, 0.19, 0.62))
    draw_arc(center, radius, 0.0, TAU, 64, Color(0.9, 0.9, 0.9, 0.75), 3.0)
    draw_circle(center + value * radius, radius * 0.36, Color(0.92, 0.72, 0.28, 0.9))
    draw_arc(center + value * radius, radius * 0.36, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.9), 2.0)
