class_name ShowFX
extends Node3D
## Effets de show achetables : bulles, jets CO2, lasers robotises, cascade d'etincelles,
## kinetic lights, mur de flammes, hologramme, drones.

var c: Club
var t := 0.0
var has := {}
var bubbles: Array[GPUParticles3D] = []
var co2_cd := 0.0
var robots: Array[MeshInstance3D] = []
var robot_mat: StandardMaterial3D
var sparkfall: Array[GPUParticles3D] = []
var sparkfall_t := 0.0
var kin: MultiMeshInstance3D
var kin_n := Vector2i(9, 4)
var kin_base := Vector3.ZERO
var kin_slam := 0.0
var flames: Array[GPUParticles3D] = []
var flame_lights: Array[OmniLight3D] = []
var flame_i := 0
var holo: Node3D
var holo_lbl: Sprite3D
var holo_ring: MeshInstance3D
var holo_pop := 0.0
var drones: MultiMeshInstance3D
var drone_n := 150
var drone_pos: PackedVector3Array
var drone_from: PackedVector3Array
var drone_to: PackedVector3Array
var drone_k := 1.0
var drone_shape := 0
var drone_center := Vector3.ZERO
var drone_scale := 1.0
var last_beat := -1


func setup(club: Club) -> void:
	c = club
	for id in ["bubbles", "co2jets", "laser_robots", "sparkfall", "kinetic", "flamewall", "hologram", "drones"]:
		has[id] = Game.has_gear(id) or c.demo
	var front := c.stage_z + 2.4
	var top: float = minf(c.ceil_h - 0.8, 9.0)
	var w := c.stage_w
	if has.bubbles:
		for s in [-1.0, 1.0]:
			var m := c._spark_mat(Vector2(1.5, 3.0), 35.0, 0.15, [Color(0.7, 0.9, 1.0, 0.0), Color(0.8, 0.95, 1.0, 0.55), Color(1.0, 0.8, 1.0, 0.0)])
			m.direction = Vector3(-s * 0.4, 0.7, 1.0)
			m.damping_min = 0.3
			m.damping_max = 0.8
			m.scale_min = 0.5
			m.scale_max = 1.3
			var p := c._particles(Vector3(s * (w * 0.5 + 0.5), 2.2, front), 90, 7.0, m, 0.35, Color(0.85, 0.95, 1.0, 0.7), true)
			p.one_shot = false
			p.explosiveness = 0.0
			p.visibility_aabb = AABB(Vector3(-30, -5, -5), Vector3(60, 25, 40))
			bubbles.append(p)
	if has.laser_robots:
		robot_mat = StandardMaterial3D.new()
		robot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		robot_mat.albedo_color = Color(0.2, 1, 0.3)
		robot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		robot_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		var len := maxf(c.size * 1.6, 30.0)
		for k in 8:
			var x := lerpf(-w * 0.45, w * 0.45, k / 7.0)
			var head := c._box(Vector3(0.3, 0.25, 0.3), Vector3(x, 1.35, front + 0.3), c._mat(Color(0.05, 0.05, 0.06), 0.0, 0.6, 0.4))
			var bm := BoxMesh.new()
			bm.size = Vector3(0.025, 0.025, len)
			var mi := MeshInstance3D.new()
			mi.mesh = bm
			mi.material_override = robot_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.layers = 4
			var pivot := Node3D.new()
			pivot.position = head.position + Vector3(0, 0.1, 0)
			add_child(pivot)
			pivot.add_child(mi)
			mi.position = Vector3(0, 0, len * 0.5)
			robots.append(mi)
	if has.sparkfall:
		var nb := 3
		for k in nb:
			var m := c._spark_mat(Vector2(0.2, 0.8), 10.0, -9.0, [Color(1, 0.95, 0.7, 1), Color(1, 0.6, 0.15, 0.9), Color(1, 0.3, 0.0, 0)])
			m.direction = Vector3(0, -1, 0)
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			m.emission_box_extents = Vector3(w / nb * 0.5, 0.05, 0.1)
			m.scale_min = 0.25
			m.scale_max = 0.5
			var p := c._particles(Vector3(lerpf(-w * 0.33, w * 0.33, k / float(nb - 1)), top, c.stage_z + 0.8), 260, 1.1, m, 0.09, Color(1, 0.8, 0.4), true)
			p.one_shot = false
			p.explosiveness = 0.0
			sparkfall.append(p)
	if has.kinetic:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var bm := BoxMesh.new()
		bm.size = Vector3(1.0, 0.07, 0.07)
		var km := StandardMaterial3D.new()
		km.vertex_color_use_as_albedo = true
		km.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.material = km
		mm.mesh = bm
		mm.instance_count = kin_n.x * kin_n.y
		kin = MultiMeshInstance3D.new()
		kin.multimesh = mm
		kin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kin_base = Vector3(0, minf(c.ceil_h - 1.2, 8.0), c.stage_z + 3.0)
		add_child(kin)
	if has.flamewall and c.venue.id != "rex":
		for k in 12:
			var x := lerpf(-w * 0.48, w * 0.48, k / 11.0)
			var pos := Vector3(x, 1.25, front + 0.1)
			if c.center:
				var a := TAU * k / 12.0
				pos = Vector3(cos(a) * 4.6, 0.3, sin(a) * 4.6)
			var m := c._spark_mat(Vector2(8, 12), 5.0, 2.0, [Color(1, 0.95, 0.6, 1), Color(1, 0.45, 0.05, 0.9), Color(0.3, 0.05, 0.0, 0)])
			m.scale_min = 0.5
			m.scale_max = 1.1
			var p := c._particles(pos, 70, 0.8, m, 0.9, Color(1, 0.6, 0.2), true)
			flames.append(p)
			c._box(Vector3(0.25, 0.2, 0.25), pos - Vector3(0, 0.1, 0), c._mat(Color(0.08, 0.08, 0.08), 0.0, 0.7, 0.3))
			if k % 3 == 0:
				var fl := OmniLight3D.new()
				fl.light_color = Color(1, 0.5, 0.1)
				fl.light_energy = 0.0
				fl.omni_range = 10.0
				fl.position = pos + Vector3(0, 2.5, 0)
				add_child(fl)
				flame_lights.append(fl)
	if has.hologram:
		holo = Node3D.new()
		holo.position = Vector3(0, maxf(minf(c.ceil_h - 2.2, 7.5), 3.0) if not c.center else 12.0, c.stage_z + 0.6)
		add_child(holo)
		holo_lbl = Sprite3D.new()
		holo_lbl.texture = load("res://assets/brand/mark.png")
		holo_lbl.pixel_size = 0.014
		holo_lbl.modulate = Color(0.3, 0.9, 1.0, 0.75)
		holo_lbl.shaded = false
		holo_lbl.double_sided = true
		holo_lbl.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		holo_lbl.layers = 4
		holo.add_child(holo_lbl)
		var tm := TorusMesh.new()
		tm.inner_radius = 2.4
		tm.outer_radius = 2.5
		tm.rings = 48
		var hm := StandardMaterial3D.new()
		hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		hm.albedo_color = Color(0.3, 0.9, 1.0, 0.6)
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		holo_ring = MeshInstance3D.new()
		holo_ring.mesh = tm
		holo_ring.material_override = hm
		holo_ring.layers = 4
		holo.add_child(holo_ring)
		# faisceau du projecteur
		var cone := CylinderMesh.new()
		cone.top_radius = 2.0
		cone.bottom_radius = 0.1
		cone.height = maxf(holo.position.y - 1.0, 0.5)
		var cm := hm.duplicate() as StandardMaterial3D
		cm.albedo_color = Color(0.3, 0.9, 1.0, 0.05)
		cm.cull_mode = BaseMaterial3D.CULL_DISABLED
		var cmi := MeshInstance3D.new()
		cmi.mesh = cone
		cmi.material_override = cm
		cmi.layers = 4
		cmi.position = Vector3(0, -cone.height * 0.5, 0)
		holo.add_child(cmi)
	if has.drones:
		drone_n = 150 if c.q > 0 else 80
		var outdoor_h := 26.0 if c.outdoor else minf(c.ceil_h - 1.5, 14.0)
		drone_scale = 1.0 if c.outdoor else clampf((c.ceil_h - 3.0) / 10.0, 0.25, 0.8)
		drone_center = Vector3(0, outdoor_h, (c.stage_z + c.size * 0.35) if not c.center else 0.0)
		var mm2 := MultiMesh.new()
		mm2.transform_format = MultiMesh.TRANSFORM_3D
		mm2.use_colors = true
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		sm.radial_segments = 6
		sm.rings = 3
		var dm := StandardMaterial3D.new()
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.vertex_color_use_as_albedo = true
		sm.material = dm
		mm2.mesh = sm
		mm2.instance_count = drone_n
		drones = MultiMeshInstance3D.new()
		drones.multimesh = mm2
		drones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(drones)
		drone_pos = _formation(0)
		drone_from = drone_pos.duplicate()
		drone_to = drone_pos.duplicate()


## Formations des drones (coordonnees locales, ~12 m de large)
func _formation(shape: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = shape * 31 + 7
	for i in drone_n:
		var u := float(i) / drone_n
		var p := Vector3.ZERO
		match shape:
			0:  # grille
				var cols := 15
				p = Vector3((i % cols - cols / 2.0) * 0.9, 0, (i / cols - drone_n / cols / 2.0) * 0.9)
			1:  # anneau vertical face au public
				p = Vector3(cos(u * TAU) * 6.0, sin(u * TAU) * 6.0, 0)
			2:  # sphere
				var phi := acos(1.0 - 2.0 * (i + 0.5) / drone_n)
				var th := PI * (1.0 + sqrt(5.0)) * i
				p = Vector3(cos(th) * sin(phi), cos(phi), sin(th) * sin(phi)) * 5.0
			3:  # spirale
				p = Vector3(cos(u * TAU * 4.0) * (1.0 + u * 5.0), u * 8.0 - 4.0, sin(u * TAU * 4.0) * (1.0 + u * 5.0))
			4:  # vague
				var cols2 := 25
				var gx := float(i % cols2) - cols2 / 2.0
				var gz := float(i / cols2)
				p = Vector3(gx * 0.6, 0, gz * 1.2 - 3.0)
			_:  # nuage
				p = Vector3(rng.randf_range(-8, 8), rng.randf_range(-3, 3), rng.randf_range(-5, 5))
		out.append(p * drone_scale)
	return out


func _drone_morph() -> void:
	drone_from = drone_pos.duplicate()
	var prev := drone_shape
	while drone_shape == prev:
		drone_shape = randi() % 5
	drone_to = _formation(drone_shape)
	drone_k = 0.0


func on_drop(power: float) -> void:
	kin_slam = 1.0
	holo_pop = 1.0
	sparkfall_t = 3.5
	for p in flames:
		p.restart()
	for l in flame_lights:
		l.light_energy = 5.0
	if has.drones:
		# explosion puis reformation
		drone_from = drone_pos.duplicate()
		drone_to = _formation(5)
		drone_k = 0.0
		get_tree().create_timer(2.0).timeout.connect(_drone_morph)
	if has.co2jets:
		for p in c.co2:
			p.restart()


func update(delta: float, e: float, beat: float, pulse: float, playing: bool, buildup: bool, pal: Array) -> void:
	t += delta
	var new_beat := c.beat_count != last_beat
	last_beat = c.beat_count
	var hot := playing and e > 0.82
	# Bulles : sur les montees et les breaks calmes
	for p in bubbles:
		p.emitting = playing and (buildup or e < 0.45)
	# Jets CO2 sur le kick
	co2_cd -= delta
	if has.co2jets and hot and new_beat and c.beat_count % 4 == 0 and co2_cd <= 0.0:
		co2_cd = 1.5
		for k in c.co2.size():
			if (k + c.beat_count / 4) % 2 == 0:
				c.co2[k].restart()
	# Lasers robotises
	if robots.size() > 0:
		var on := playing and (e > 0.5 or buildup)
		robot_mat.albedo_color = Color(pal[1], 0.9 if on else 0.0)
		var mode := (c.beat_count / 16) % 3
		for k in robots.size():
			var r := robots[k]
			r.visible = on
			var pv := r.get_parent() as Node3D
			var kk := float(k) / (robots.size() - 1) - 0.5
			match mode:
				0:  # balayage en eventail sur la foule
					pv.rotation = Vector3(-0.04 - 0.05 * sin(t * 1.3 + k), kk * 1.2 + sin(t * 0.9) * 0.5, 0)
				1:  # tunnel : convergent vers un point
					pv.rotation = Vector3(-0.02 + sin(t * 2.0) * 0.03, -kk * 0.35, 0)
				2:  # ciseaux sur le temps
					pv.rotation = Vector3(-0.06, (kk + (0.3 if k % 2 == 0 else -0.3) * sin(t * 2.5)) * 1.1, 0)
			if buildup:
				pv.rotation.x = -0.02 + 0.25 * sin(t * 0.5)
	# Cascade d'etincelles
	sparkfall_t -= delta
	if has.sparkfall and hot and new_beat and c.beat_count % 64 == 32:
		sparkfall_t = 3.0
	for p in sparkfall:
		p.emitting = sparkfall_t > 0.0 and playing
	# Kinetic lights
	if kin:
		kin_slam = maxf(kin_slam - delta * 0.6, 0.0)
		var mm := kin.multimesh
		var amp := 0.6 + e * 1.2
		var i := 0
		for zz in kin_n.y:
			for xx in kin_n.x:
				var x := (xx - (kin_n.x - 1) * 0.5) * 1.3
				var z := zz * 1.4
				var y := sin(t * 1.2 + xx * 0.55 + zz * 0.9) * amp * 0.5 - kin_slam * 3.0 * (1.0 - absf(sin(xx * 0.7)))
				if buildup:
					y = -1.5 + fposmod(t * 0.25, 1.0) * 1.5
				var rot := Basis(Vector3.FORWARD, sin(t * 0.8 + xx * 0.4) * 0.25 * e)
				mm.set_instance_transform(i, Transform3D(rot, kin_base + Vector3(x, y, z)))
				var lc: Color = pal[(xx + zz) % 2]
				var lvl := (0.15 + 0.85 * e) * (0.6 + 0.4 * pulse) if playing else 0.05
				mm.set_instance_color(i, lc * lvl * 1.1)
				i += 1
	# Mur de flammes : chenillard quand ca tape fort
	for l in flame_lights:
		l.light_energy = maxf(l.light_energy - delta * 6.0, 0.0)
	if flames.size() > 0 and playing and e > 0.92 and new_beat and c.beat_count % 2 == 0:
		var n := flames.size()
		for j in [flame_i % n, (n - 1 - flame_i % n)]:
			flames[j].restart()
		flame_i += 1
		if flame_lights.size() > 0:
			flame_lights[flame_i % flame_lights.size()].light_energy = 3.0
	# Hologramme
	if holo:
		holo_pop = maxf(holo_pop - delta * 0.8, 0.0)
		holo.visible = playing or c.demo
		holo.rotation.y = sin(t * 0.4) * 0.5
		var flick := 0.55 + 0.25 * sin(t * 37.0) * sin(t * 13.0) + 0.2 * pulse
		holo_lbl.modulate = Color(pal[1].lerp(Color(0.3, 0.9, 1.0), 0.6), clampf(flick, 0.2, 0.95))
		var sc := 1.0 + holo_pop * 0.6 + pulse * 0.05 * e
		holo.scale = Vector3.ONE * sc
		holo_ring.rotation = Vector3(PI / 2 + sin(t * 0.7) * 0.3, t * 1.2, 0)
	# Drones
	if drones:
		if new_beat and c.beat_count % 32 == 0 and drone_k >= 1.0:
			_drone_morph()
		drone_k = minf(drone_k + delta * 0.45, 1.0)
		var kk := drone_k * drone_k * (3.0 - 2.0 * drone_k)
		var mm2 := drones.multimesh
		var show := playing or c.demo
		drones.visible = show
		var rot := Basis(Vector3.UP, t * 0.15)
		for i in drone_n:
			drone_pos[i] = drone_from[i].lerp(drone_to[i], kk)
			var p := rot * drone_pos[i] + Vector3(0, sin(t * 1.5 + i * 0.3) * 0.08, 0)
			mm2.set_instance_transform(i, Transform3D(Basis(), drone_center + p))
			var col: Color = pal[i % 2] if drone_shape % 2 == 0 else Color(1, 1, 1)
			var tw := 0.6 + 0.4 * sin(t * 6.0 + i * 1.7) * pulse
			mm2.set_instance_color(i, col * (1.5 + e * 2.0) * tw)
