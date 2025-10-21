extends Node2D
class_name RegionNode

@onready var poly: Polygon2D = Polygon2D.new()
@onready var area := CollisionPolygon2D.new()

var region_id: String
var region_name: String

func _ready() -> void:
	add_child(poly)
	add_child(area)
	poly.antialiased = true
	poly.color = Color(0.85,0.85,0.85)
	area.input_pickable = true
	area.mouse_filter = Control.MOUSE_FILTER_PASS

func set_polygon(points:PackedVector2Array) -> void:
	poly.polygon = points
	area.polygon = points

func set_fill_color(c:Color) -> void:
	poly.color = c.lightened(0.05)

func _input_event(viewport, event, shape_idx) -> void:
	if event is InputEventMouseMotion:
		poly.color = poly.color.lightened(0.02)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var s := GlobalState.region_state.get(region_id, {})
		var support := s.get("support", {})
		var leader := GlobalState.get_leader_for_region(region_id)
		var payload := {
			"id": region_id,
			"name": region_name,
			"support": support,
			"leader": leader,
			"population": s.get("population", 0),
			"volatility": s.get("volatility", 1.0)
		}
		get_tree().call_group("hud", "show_region_tooltip", get_global_mouse_position(), payload)
