extends Node
class_name GlobalState

# Parties for MVP
var parties := [
	{"id":"blue","name":"Unity","color":Color.hex("1E90FF")},
	{"id":"red","name":"Labouria","color":Color.hex("D32F2F")},
	{"id":"green","name":"Greens","color":Color.hex("2E7D32")}
]

# Region state keyed by region id
var region_state := {} # { id: { support={partyId:float}, population:int, volatility:float, name:String } }

signal region_updated(id:String)
signal election_complete(results:Dictionary)

func set_region_meta(id:String, name:String, population:int, volatility:float) -> void:
	if not region_state.has(id):
		region_state[id] = {}
	region_state[id].name = name
	region_state[id].population = population
	region_state[id].volatility = volatility
	region_state[id].support = region_state[id].get("support", {})

func ensure_support_keys(id:String) -> void:
	if not region_state.has(id):
		return
	for p in parties:
		if not region_state[id].support.has(p.id):
			# random-ish baseline
			region_state[id].support[p.id] = clamp(randf()*0.4, 0.1, 0.5)
	_normalize_support(id)

func _normalize_support(id:String) -> void:
	var s := region_state[id].support
	var total := 0.0
	for v in s.values():
		total += v
	if total <= 0: return
	for k in s.keys():
		s[k] = s[k] / total

func get_leader_for_region(id:String) -> String:
	if not region_state.has(id): return ""
	var s := region_state[id].support
	var best_p := ""
	var best_v := -1.0
	for p in s.keys():
		if s[p] > best_v:
			best_v = s[p]; best_p = p
	return best_p

func get_party_color(party_id:String) -> Color:
	for p in parties:
		if p.id == party_id:
			return p.color
	return Color.DIM_GRAY

func simulate_election_fptp(region_ids:Array) -> Dictionary:
	var seats := {}
	for p in parties:
		seats[p.id] = 0
	for id in region_ids:
		var winner := get_leader_for_region(id)
		if winner != "":
			seats[winner] += 1
	emit_signal("election_complete", seats)
	return seats
