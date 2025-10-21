extends Node2D

@export var geojson_path: String = "res://Data/uk_macro.geojson"
@export var regions_csv_path: String = "res://Data/regions.csv"

var _bbox_min := Vector2(INF, INF)
var _bbox_max := Vector2(-INF, -INF)
var _region_nodes := {} # id -> RegionNode

func _ready() -> void:
	randomize()
	_load_regions_csv()
	var features := _load_geojson()
	_compute_bounds(features)
	_spawn_regions(features)
	_color_regions()

func _load_geojson() -> Array:
	var f := FileAccess.open(geojson_path, FileAccess.READ)
	if f == null:
		push_error("GeoJSON not found: %s" % geojson_path)
		return []
	var text := f.get_as_text()
	var data := JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("features"):
		push_error("Invalid GeoJSON")
		return []
	return data.features

func _compute_bounds(features:Array) -> void:
	_bbox_min = Vector2(INF, INF)
	_bbox_max = Vector2(-INF, -INF)
	for feat in features:
		var geom := feat.geometry
		var coords := geom.coordinates
		var t := geom.type
		if t == "Polygon":
			_update_bounds_poly(coords[0])
		elif t == "MultiPolygon":
			for poly in coords:
				_update_bounds_poly(poly[0])

func _update_bounds_poly(ring:Array) -> void:
	for p in ring:
		var lon := float(p[0]); var lat := float(p[1])
		_bbox_min.x = min(_bbox_min.x, lon); _bbox_min.y = min(_bbox_min.y, lat)
		_bbox_max.x = max(_bbox_max.x, lon); _bbox_max.y = max(_bbox_max.y, lat)

func _lonlat_to_screen(lon:float, lat:float) -> Vector2:
	# Normalize to 0..1 within bbox, then scale to viewport
	var size := _bbox_max - _bbox_min
	if size.x == 0 or size.y == 0:
		return Vector2.ZERO
	var nx := (lon - _bbox_min.x) / size.x
	var ny := 1.0 - (lat - _bbox_min.y) / size.y  # invert y for screen coords
	var vp := get_viewport_rect().size
	# Margin padding
	var pad := 64.0
	var scale := (vp - Vector2(pad*2, pad*2))
	return Vector2(pad, pad) + Vector2(nx * scale.x, ny * scale.y)

func _spawn_regions(features:Array) -> void:
	for feat in features:
		var props := feat.properties
		var id := str(props.get("id", props.get("NAME", "r?")))
		var name := str(props.get("name", props.get("NAME", id)))
		var geom := feat.geometry
		var node := load("res://Scenes/RegionNode.tscn").instantiate()
		node.region_id = id
		node.region_name = name
		add_child(node)
		_region_nodes[id] = node

		var t := geom.type
		if t == "Polygon":
			var outer := geom.coordinates[0]
			node.set_polygon(_ring_to_points(outer))
		elif t == "MultiPolygon":
			var pts := PackedVector2Array()
			for poly in geom.coordinates:
				var outer2 := poly[0]
				pts.append_array(_ring_to_points(outer2))
			node.set_polygon(pts)

		GlobalState.ensure_support_keys(id)

func _ring_to_points(ring:Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p in ring:
		pts.append(_lonlat_to_screen(float(p[0]), float(p[1])))
	return pts

func _color_regions() -> void:
	for id in _region_nodes.keys():
		var party := GlobalState.get_leader_for_region(id)
		var c := GlobalState.get_party_color(party)
		_region_nodes[id].set_fill_color(c)

func _load_regions_csv() -> void:
	# CSV columns: id,name,population,volatility
	var f := FileAccess.open(regions_csv_path, FileAccess.READ)
	if f == null: return
	var i := 0
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		if line == "" or line.begins_with("#"): continue
		if i == 0 and line.find("id,") == 0:
			i += 1
			continue
		i += 1
		var cols := line.split(",")
		if cols.size() < 4: continue
		var id := cols[0]
		var name := cols[1]
		var pop := int(cols[2])
		var vol := float(cols[3])
		GlobalState.set_region_meta(id, name, pop, vol)

func recolor() -> void:
	_color_regions()

func run_election() -> Dictionary:
	var ids := _region_nodes.keys()
	return GlobalState.simulate_election_fptp(ids)
