class_name Backstage
extends Node3D
## Loge avant le set : playlist, conseils du manager, preparation, puis montee sur scene.

signal go(ctx: Dictionary)

var ctx: Dictionary
var me := DJModel.new()
var manager := DJModel.new()
var cam := Camera3D.new()
var t := 0.0
var selected := {}
var prep := ""
var ui: Control


func _mat(c: Color, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.7
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m


func _box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func setup(c: Dictionary) -> void:
	ctx = c


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.25, 0.2)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.ssao_enabled = Game.quality > 0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	# Piece
	_box(Vector3(8, 0.1, 6), Vector3(0, -0.05, 0), Mats.wood(Color(0.2, 0.11, 0.06)))
	_box(Vector3(8, 3.2, 0.2), Vector3(0, 1.6, -3), Mats.brick(Color(0.3, 0.12, 0.08)))
	_box(Vector3(0.2, 3.2, 6), Vector3(-4, 1.6, 0), Mats.concrete(Color(0.25, 0.24, 0.24)))
	_box(Vector3(0.2, 3.2, 6), Vector3(4, 1.6, 0), Mats.concrete(Color(0.25, 0.24, 0.24)))
	_box(Vector3(8, 0.2, 6), Vector3(0, 3.2, 0), Mats.concrete(Color(0.1, 0.1, 0.1)))
	# Canape
	var sofa := _mat(Color(0.35, 0.05, 0.08))
	_box(Vector3(2.4, 0.45, 0.9), Vector3(-2.3, 0.25, -2.3), sofa)
	_box(Vector3(2.4, 0.6, 0.25), Vector3(-2.3, 0.65, -2.7), sofa)
	# Miroir avec ampoules
	_box(Vector3(1.6, 1.0, 0.05), Vector3(1.8, 1.6, -2.88), _mat(Color(0.6, 0.7, 0.8), 0.15))
	for k in 8:
		var a := k / 8.0 * TAU
		var b := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.05
		sp.height = 0.1
		b.mesh = sp
		b.material_override = _mat(Color(1, 0.85, 0.5), 6.0)
		b.position = Vector3(1.8 + cos(a) * 0.9, 1.6 + sin(a) * 0.6, -2.84)
		add_child(b)
	_box(Vector3(1.8, 0.08, 0.6), Vector3(1.8, 0.8, -2.6), Mats.wood())
	# Flight cases, posters, porte
	_box(Vector3(0.9, 0.7, 0.6), Vector3(3.2, 0.35, 1.5), Mats.metal(Color(0.1, 0.1, 0.1)))
	_box(Vector3(0.9, 0.5, 0.6), Vector3(3.2, 0.95, 1.5), Mats.metal(Color(0.12, 0.12, 0.12)))
	for k in 4:
		_box(Vector3(0.6, 0.85, 0.02), Vector3(-3.2 + k * 0.8, 2.0, -2.88), _mat(Color.from_hsv(k * 0.23, 0.7, 0.6), 0.6))
	_box(Vector3(1.0, 2.2, 0.08), Vector3(3.95, 1.1, -0.5), _mat(Color(0.1, 0.1, 0.12)))
	var sign := Label3D.new()
	sign.font = UITheme.font("head")
	sign.text = "STAGE >"
	sign.font_size = 60
	sign.pixel_size = 0.01
	sign.modulate = Color(0.2, 1, 0.3) * 2.0
	sign.shaded = false
	sign.position = Vector3(3.88, 2.45, -0.5)
	sign.rotation.y = -PI / 2
	add_child(sign)
	var l := OmniLight3D.new()
	l.position = Vector3(0, 2.6, 0)
	l.omni_range = 8.0
	l.light_energy = 0.9
	l.light_color = Color(1, 0.8, 0.6)
	l.shadow_enabled = Game.quality > 0
	add_child(l)
	var red := OmniLight3D.new()
	red.position = Vector3(3.5, 2.5, -0.5)
	red.light_color = ctx.venue.color
	red.light_energy = 1.0
	add_child(red)
	# Personnages
	add_child(me)
	me.build(Game.avatar, ctx.venue.color, 1)
	add_child(manager)
	manager.build({"skin": 1, "hair": 0, "hair_col": 4, "top": 0, "top_col": 0, "pants_col": 0, "phones": 0, "glasses": true, "tattoo": false, "chain": true}, Color(0.6, 0.6, 0.6), 1)
	add_child(cam)
	cam.fov = 55
	cam.current = true
	_ui()


func _process(d: float) -> void:
	t += d
	var b := sin(t * 2.5) * 0.5 + 0.5
	me.pose(d, Vector3(-0.4, 0, 0), 0.4, [Vector3(-0.7, 1.0, 0.2), Vector3(-0.1, 1.0, 0.3)], b * 0.3, 0.2)
	manager.pose(d, Vector3(0.9, 0, -0.4), -0.6, [Vector3(1.1, 1.1, 0.0), Vector3(0.6, 1.4, -0.1 + sin(t * 3.0) * 0.1)], 0.0, 0.0)
	cam.position = Vector3(sin(t * 0.08) * 0.8 + 0.3, 1.7, 3.6)
	cam.look_at(Vector3(1.5, 1.2, -0.6))


func _ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = UITheme.make(ctx.venue.color, 15)
	layer.add_child(ui)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	panel.custom_minimum_size.x = 640
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_top = 20
	panel.offset_bottom = -20
	panel.offset_right = -20
	ui.add_child(panel)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	sc.add_child(vb)
	var title := Label.new()
	title.text = "BACKSTAGE  -  %s, %s" % [ctx.venue.name, ctx.city.name]
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", ctx.venue.color)
	vb.add_child(title)
	var b: Dictionary = ctx.booking
	var info := Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD
	var who := "%d personnes" % (ctx.venue.crowd + ctx.venue.far)
	if b.has("party"):
		who = "%d entrées vendues (ta soirée)" % ctx.attendance
	info.text = "%s  -  goût du public : %s%s  -  fatigue %d %%" % [who, Career.TASTE_NAMES[ctx.taste], ("  -  météo : " + ctx.weather) if ctx.weather != "" else "", int(Game.cr.fatigue)]
	vb.add_child(info)

	var mh := Label.new()
	mh.text = "TON MANAGER"
	mh.add_theme_font_size_override("font_size", 19)
	vb.add_child(mh)
	var tip := Label.new()
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	var lines := ["« Ici, le public adore le son %s : passe ce genre de morceaux pour +20 %% d'énergie. »" % Career.TASTE_NAMES[ctx.taste]]
	if ctx.weather != "":
		lines.append("« Il fait %s dehors, la foule sera un peu moins chaude. Compense avec des drops. »" % ctx.weather)
	if not ctx.battle.is_empty():
		lines.append("« %s est en forme (niveau %d). Ne lui laisse aucune chance ! »" % [ctx.battle.name, int(ctx.battle.skill)])
	if b.has("special"):
		lines.append("« C'est %s : la soirée la plus importante de ta vie. »" % b.special)
	if Game.cr.fatigue > 60:
		lines.append("« Tu as l'air crevé... prends un café avant de monter. »")
	tip.text = "\n".join(lines)
	vb.add_child(tip)
	var ph := Label.new()
	ph.text = "Préparation (un seul choix) :"
	vb.add_child(ph)
	var hb := HBoxContainer.new()
	vb.add_child(hb)
	var opts := [["Café serré (-10 fatigue)", "coffee"], ["Chauffer la salle (énergie de départ +12)", "warm"], ["Repérage du son (synchro plus tolérante)", "ear"]]
	var group := ButtonGroup.new()
	for o in opts:
		var bt := Button.new()
		bt.text = o[0]
		bt.toggle_mode = true
		bt.button_group = group
		bt.add_theme_font_size_override("font_size", 12)
		bt.toggled.connect(func(on):
			if on:
				prep = o[1])
		hb.add_child(bt)

	var pl := Label.new()
	pl.text = "TA PLAYLIST (8 max, elle s'affichera en premier sur les platines)"
	pl.add_theme_font_size_override("font_size", 19)
	vb.add_child(pl)
	var grid := GridContainer.new()
	grid.columns = 2
	vb.add_child(grid)
	for tr in Game.tracks:
		var cb := CheckBox.new()
		var tag: String = (Career.TASTE_NAMES.get(tr.lead, "") if tr.gen else ("ton son" + (" *" if Career.is_released(tr.name) else "")))
		cb.text = "%s (%s)" % [tr.name, tag]
		cb.clip_text = true
		cb.custom_minimum_size.x = 290
		cb.add_theme_font_size_override("font_size", 12)
		if tr.gen and tr.lead == ctx.taste:
			cb.add_theme_color_override("font_color", Color(0.3, 1, 0.4))
		cb.toggled.connect(func(on):
			if on and selected.size() >= 8:
				cb.set_pressed_no_signal(false)
				return
			if on:
				selected[tr.name] = true
			else:
				selected.erase(tr.name))
		grid.add_child(cb)
	var go_b := Button.new()
	go_b.text = "MONTER SUR SCÈNE"
	go_b.custom_minimum_size.y = 50
	go_b.add_theme_font_size_override("font_size", 22)
	go_b.pressed.connect(func():
		if prep == "coffee":
			Game.cr.fatigue = maxf(Game.cr.fatigue - 10.0, 0.0)
		ctx.prep = prep
		ctx.playlist = selected.keys()
		go.emit(ctx))
	vb.add_child(go_b)
