extends Control

func _draw() -> void:
    var c := size * 0.5
    draw_circle(c, 88.0, Color(0.035, 0.055, 0.09, 0.88))
    draw_arc(c, 88.0, 0.0, TAU, 64, Color(0.92, 0.35, 0.72), 4.0, true)
    draw_rect(Rect2(c + Vector2(-80,-18), Vector2(160,10)), Color(0.42,0.48,0.52), true)
    draw_rect(Rect2(c + Vector2(-18,-80), Vector2(10,160)), Color(0.42,0.48,0.52), true)
    draw_rect(Rect2(c + Vector2(-66,35), Vector2(132,7)), Color(0.42,0.48,0.52), true)
    draw_rect(Rect2(c + Vector2(35,-66), Vector2(7,132)), Color(0.42,0.48,0.52), true)
    draw_circle(c + Vector2(-34,-30), 6.0, Color(0.18,0.95,0.62))
    draw_circle(c + Vector2(42,28), 6.0, Color(0.98,0.35,0.72))
    draw_colored_polygon(PackedVector2Array([c + Vector2(0,-12), c + Vector2(-8,9), c + Vector2(0,5), c + Vector2(8,9)]), Color.WHITE)
    draw_string(ThemeDB.fallback_font, c + Vector2(-5,78), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 15, Color.WHITE)
