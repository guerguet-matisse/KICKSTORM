class_name FestPoster
extends RefCounted
## Affiche de festival generee : line-up par etages, ton nom grossit avec ton classement.


static func make(v: Dictionary, secret := false, day := -1) -> Control:
	var col: Color = v.color
	var root := PanelContainer.new()
	root.custom_minimum_size = Vector2(460, 640)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col.darkened(0.82)
	sb.border_color = col
	sb.set_border_width_all(4)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 22
	sb.content_margin_bottom = 22
	root.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	root.add_child(vb)
	var lbl := func(text: String, font: String, size: int, c: Color) -> Label:
		var l := Label.new()
		l.text = text
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.add_theme_font_override("font", UITheme.font(font))
		l.add_theme_font_size_override("font_size", size)
		l.add_theme_color_override("font_color", c)
		vb.add_child(l)
		return l
	var year := int((Game.cr.get("day", 1) - 1) / Career.YEAR) + 2027
	lbl.call(v.name.to_upper(), "head", 52, Color.WHITE)
	lbl.call("%s  ·  %d%s" % [Career.city(v.city).name.to_upper(), year, ("  ·  JOUR %d" % day) if day > 0 else ""], "semi", 18, col.lightened(0.3))
	var rule := ColorRect.new()
	rule.color = col
	rule.custom_minimum_size.y = 3
	vb.add_child(rule)
	var tiers := Career.lineup(v, secret)
	var sizes := [44, 30, 21, 15]
	for k in 4:
		var hb := HFlowContainer.new()
		hb.alignment = FlowContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("h_separation", 14)
		vb.add_child(hb)
		for n in tiers[k]:
			var me: bool = String(n).begins_with("*")
			var l := Label.new()
			l.text = String(n).trim_prefix("*")
			l.add_theme_font_override("font", UITheme.font("head" if k < 2 else "bold"))
			l.add_theme_font_size_override("font_size", sizes[k] + (4 if me else 0))
			l.add_theme_color_override("font_color", UITheme.GOLD if me else Color(1, 1, 1, 1.0 - k * 0.15))
			if me:
				l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
				l.add_theme_constant_override("outline_size", 6)
			hb.add_child(l)
		if k < 3:
			var sp := Control.new()
			sp.custom_minimum_size.y = 6
			vb.add_child(sp)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(fill)
	lbl.call("BILLETS SUR KICKSTORM.TICKETS  ·  18+", "cond", 13, Color(1, 1, 1, 0.6))
	return root


## Version 3D (panneau d'affichage geant dans le festival)
static func billboard(club: Node3D, v: Dictionary, pos: Vector3, rot_y: float, h := 7.0) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(460, 640)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	club.add_child(vp)
	var p := make(v)
	p.theme = UITheme.make(v.color, 14)
	p.size = Vector2(460, 640)
	vp.add_child(p)
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(h * 460.0 / 640.0, h)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = vp.get_texture()
	m.emission_enabled = true
	m.emission_texture = vp.get_texture()
	m.emission_energy_multiplier = 0.6
	m.roughness = 0.8
	mi.material_override = m
	mi.position = pos
	mi.rotation.y = rot_y
	club.add_child(mi)
	var frame := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(qm.size.x + 0.4, h + 0.4, 0.2)
	frame.mesh = bm
	frame.position = pos - Vector3(sin(rot_y), 0, cos(rot_y)) * 0.12
	frame.rotation.y = rot_y
	frame.material_override = Mats.metal(Color(0.15, 0.15, 0.16))
	club.add_child(frame)
	for s in [-1.0, 1.0]:
		var leg := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.2, pos.y - h * 0.5, 0.2)
		leg.mesh = lm
		leg.position = Vector3(pos.x + cos(rot_y) * s * qm.size.x * 0.4, (pos.y - h * 0.5) * 0.5, pos.z - sin(rot_y) * s * qm.size.x * 0.4)
		leg.material_override = frame.material_override
		club.add_child(leg)
