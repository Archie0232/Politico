extends CanvasLayer

@onready var tooltip := %Tooltip
@onready var title := %Title
@onready var info := %Info
@onready var run_btn := %RunElection

func _ready() -> void:
	run_btn.pressed.connect(_on_run_election)

func show_region_tooltip(screen_pos:Vector2, payload:Dictionary) -> void:
	title.text = payload.get("name", payload.get("id","Region"))
	var lines := []
	lines.append("[b]Population:[/b] %s" % payload.get("population",0))
	lines.append("[b]Volatility:[/b] %.2f" % payload.get("volatility",1.0))
	lines.append("[b]Leader:[/b] %s" % payload.get("leader","—"))
	lines.append("[b]Support:[/b]")
	for p in GlobalState.parties:
		var v := payload.support.get(p.id, 0.0) * 100.0
		lines.append(" - [color=%s]%s[/color]: %.1f%%" % [p.color.to_html(false), p.name, v])
	info.clear()
	info.append_bbcode("\n".join(lines))
	tooltip.global_position = screen_pos + Vector2(12, 12)
	tooltip.visible = true

func _on_run_election() -> void:
	var seats := get_parent().call("run_election")
	var txt := "[b]Seats:[/b]\n"
	for p in GlobalState.parties:
		txt += " - [color=%s]%s[/color]: %d\n" % [p.color.to_html(false), p.name, seats.get(p.id,0)]
	info.append_bbcode("\n" + txt)
