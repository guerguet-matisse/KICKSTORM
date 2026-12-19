class_name Crowd
extends Node3D
## Foule d'humanoides low-poly articules (MultiMesh) : 5 styles de danse, marche, reaction aux drops.

enum { JUMP, HEADBANG, FIST, WAVE, SHUFFLE }

const THIGH := 0.46
const SHIN := 0.46
const UARM := 0.3
const FARM := 0.28

var mm := {}
var people: Array = []
var stage_z := 0.0
var door := Vector3.ZERO
var t := 0.0
var burst := 0.0
var hidden_xf := Transform3D(Basis().scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0, -10, 0))


static func seg_xf(a: Vector3, b: Vector3, fwd: Vector3) -> Transform3D:
	var d := b - a
	var y := d.normalized()
	var x := y.cross(fwd).normalized()
	if x.length() < 0.1:
		x = y.cross(Vector3.RIGHT).normalized()
	var z := x.cross(y)
	return Transform3D(Basis(x, y, z), (a + b) * 0.5)


func _make(name: String, mesh: Mesh, count: int) -> void:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.75
	if name == "head":
		m.albedo_texture = BodyMesh.face_texture()
		m.roughness = 0.6
	if mesh is PrimitiveMesh:
		(mesh as PrimitiveMesh).material = m
	else:
		mesh = (mesh as ArrayMesh).duplicate()
		mesh.surface_set_material(0, m)
	var mmesh := MultiMesh.new()
	mmesh.transform_format = MultiMesh.TRANSFORM_3D
	mmesh.use_colors = true
	mmesh.mesh = mesh
	mmesh.instance_count = count
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mmesh
	add_child(mi)
	mm[name] = mmesh


static func _cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 8
	c.rings = 2
	return c


func build(count: int, stage: float, size: float, outdoor: bool, center := false, area := Rect2()) -> void:
	stage_z = stage
	area_rect = area
	is_center = center
	door = Vector3(size * 0.75, 0, size * 0.55) if not outdoor else Vector3(size * 0.2, 0, size * 1.1)
	_make("torso", BodyMesh.torso(), count)
	var hips := BoxMesh.new()
	hips.size = Vector3(0.32, 0.18, 0.2)
	_make("hips", hips, count)
	_make("head", BodyMesh.head(), count)
	var hair := SphereMesh.new()
	hair.radius = 0.122
	hair.height = 0.14
	hair.is_hemisphere = true
	hair.radial_segments = 10
	hair.rings = 4
	_make("hair", hair, count)
	_make("uarm", BodyMesh.limb(0.06, 0.05, UARM), count * 2)
	_make("farm", BodyMesh.limb(0.05, 0.04, FARM), count * 2)
	_make("thigh", BodyMesh.limb(0.088, 0.066, THIGH), count * 2)
	_make("shin", BodyMesh.limb(0.064, 0.05, SHIN), count * 2)
	var shoe := BoxMesh.new()
	shoe.size = Vector3(0.11, 0.08, 0.24)
	_make("shoe", shoe, count * 2)
	# variantes : cheveux longs, casquette, chignon, crete, capuche, sac a dos
	var hl := BoxMesh.new()
	hl.size = Vector3(0.23, 0.3, 0.07)
	_make("hair_long", hl, count)
	var cap := SphereMesh.new()
	cap.radius = 0.128
	cap.height = 0.13
	cap.is_hemisphere = true
	cap.radial_segments = 10
	cap.rings = 3
	_make("cap", cap, count)
	var visor := BoxMesh.new()
	visor.size = Vector3(0.2, 0.02, 0.12)
	_make("visor", visor, count)
	var bun := SphereMesh.new()
	bun.radius = 0.06
	bun.height = 0.12
	bun.radial_segments = 8
	bun.rings = 4
	_make("bun", bun, count)
	var mo := BoxMesh.new()
	mo.size = Vector3(0.045, 0.09, 0.24)
	_make("mohawk", mo, count)
	var hood := SphereMesh.new()
	hood.radius = 0.15
	hood.height = 0.3
	hood.radial_segments = 10
	hood.rings = 5
	_make("hood", hood, count)
	var bag := BoxMesh.new()
	bag.size = Vector3(0.26, 0.32, 0.12)
	_make("bag", bag, count)
	for k in VARIANTS:
		for i in count:
			mm[k].set_instance_transform(i, hidden_xf)

	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var z0 := stage_z + 3.5
	var z1 := size * 0.55
	var w := minf(size * 0.7, 6.0 + count * 0.06)
	var skins := [Color(0.95, 0.78, 0.62), Color(0.82, 0.6, 0.45), Color(0.55, 0.38, 0.25), Color(0.32, 0.21, 0.15)]
	var hairs := [Color(0.05, 0.04, 0.03), Color(0.25, 0.15, 0.07), Color(0.75, 0.6, 0.3), Color(0.5, 0.1, 0.05), Color(0.9, 0.2, 0.6), Color(0.1, 0.5, 1.0)]
	var pants := [Color(0.08, 0.08, 0.1), Color(0.1, 0.15, 0.3), Color(0.2, 0.2, 0.2), Color(0.25, 0.22, 0.15), Color(0.35, 0.33, 0.28), Color(0.55, 0.5, 0.42), Color(0.15, 0.25, 0.12)]
	var neon := [Color(0.2, 1.0, 0.3), Color(1.0, 0.2, 0.7), Color(1.0, 0.9, 0.1), Color(0.1, 0.8, 1.0), Color(1.0, 0.45, 0.05)]
	for i in count:
		var spot := Vector3(rng.randf_range(-w, w), 0, z0 + pow(rng.randf(), 1.6) * (z1 - z0))
		if center:
			var a := rng.randf() * TAU
			var r := 5.0 + pow(rng.randf(), 1.3) * (size * 0.42 - 5.0)
			spot = Vector3(cos(a) * r, 0, sin(a) * r)
		elif area.size.x > 0.0:
			spot = Vector3(area.position.x + rng.randf() * area.size.x, 0, area.position.y + pow(rng.randf(), 1.4) * area.size.y)
		var shirt := Color.from_hsv(rng.randf(), rng.randf_range(0.3, 0.9), rng.randf_range(0.15, 0.8))
		var rs := rng.randf()
		if rs < 0.38:
			shirt = Color(0.05, 0.05, 0.06)  # le noir domine en techno
		elif rs < 0.48:
			shirt = Color(0.88, 0.88, 0.86)
		elif rs < 0.56:
			shirt = neon[rng.randi() % neon.size()]
		var skin: Color = skins[rng.randi() % skins.size()]
		var pant: Color = pants[rng.randi() % pants.size()]
		# manches : 0 debardeur, 1 t-shirt, 2 manches longues / sweat
		var sleeve := rng.randi_range(0, 2) if rng.randf() < 0.85 else 1
		var shorts := rng.randf() < 0.15
		var ht: int = [0, 0, 0, 1, 1, 2, 3, 4, 5, 6][rng.randi() % 10]
		people.append({
			"spot": spot, "cur": spot, "here": true, "off": rng.randf_range(-0.07, 0.07),
			"amp": rng.randf_range(0.6, 1.3), "seed": rng.randf() * 10.0, "style": rng.randi() % 5,
			"speed": rng.randf_range(1.3, 2.0), "scale": rng.randf_range(0.88, 1.1), "walk": 0.0,
			"w": rng.randf_range(0.85, 1.22), "ht": ht, "bag": rng.randf() < 0.14,
		})
		var hc: Color = hairs[rng.randi() % hairs.size()] if rng.randf() < 0.85 else shirt.inverted()
		mm.hair_long.set_instance_color(i, hc)
		mm.bun.set_instance_color(i, hc)
		mm.mohawk.set_instance_color(i, hc if rng.randf() < 0.6 else neon[rng.randi() % neon.size()])
		var capc := Color.from_hsv(rng.randf(), 0.6, rng.randf_range(0.1, 0.7))
		mm.cap.set_instance_color(i, capc)
		mm.visor.set_instance_color(i, capc)
		mm.hood.set_instance_color(i, shirt)
		mm.bag.set_instance_color(i, Color(0.06, 0.06, 0.07) if rng.randf() < 0.7 else neon[rng.randi() % neon.size()])
		mm.torso.set_instance_color(i, shirt)
		mm.hips.set_instance_color(i, pant)
		mm.head.set_instance_color(i, skin)
		mm.hair.set_instance_color(i, hc)
		for s in 2:
			mm.uarm.set_instance_color(i * 2 + s, skin if sleeve == 0 else shirt)
			mm.farm.set_instance_color(i * 2 + s, shirt if sleeve == 2 else skin)
			mm.thigh.set_instance_color(i * 2 + s, pant)
			mm.shin.set_instance_color(i * 2 + s, skin if shorts else pant)
			mm.shoe.set_instance_color(i * 2 + s, Color(0.9, 0.9, 0.9) if rng.randf() < 0.3 else Color(0.04, 0.04, 0.04))


func drop() -> void:
	burst = 2.2
	if pit_mode == "wall":
		pit_mode = "rush"
		pit_t = 0.0
	elif pit_mode == "" and pit_cd <= 0.0 and last_e > 0.8 and randf() < 0.45:
		_start_pit("circle")


# ---------- Circle pit / wall of death ----------

var pit_mode := ""      # "", "wall", "rush", "circle"
var pit_t := 0.0
var pit_cd := 0.0
var pit_center := Vector3.ZERO
var pit_r := 4.0
var pit_members: Array[int] = []
var build_t := 0.0
var last_e := 0.0
var area_rect := Rect2()
var is_center := false
signal pit_started(kind: String)


func _start_pit(kind: String) -> void:
	pit_members.clear()
	if area_rect.size.x > 0.0 and not is_center:
		pit_center = Vector3(area_rect.position.x + area_rect.size.x * 0.5, 0, area_rect.position.y + area_rect.size.y * 0.35)
	elif is_center:
		pit_center = Vector3(0, 0, 9.0)
	else:
		pit_center = Vector3(0, 0, stage_z + 7.0)
	pit_r = clampf(area_rect.size.x * 0.25, 3.0, 6.0) if area_rect.size.x > 0.0 else 4.0
	for i in people.size():
		var pp: Dictionary = people[i]
		if pp.here and (pp.spot as Vector3).distance_to(pit_center) < pit_r:
			pit_members.append(i)
	if pit_members.size() < 8:
		pit_mode = ""
		return
	pit_mode = kind
	pit_t = 0.0
	pit_started.emit(kind)


func _pit_target(i: int, p: Dictionary) -> Vector3:
	var sp: Vector3 = p.spot
	var dx := sp.x - pit_center.x
	var sg := 1.0 if dx >= 0.0 else -1.0
	match pit_mode:
		"wall":
			# la foule s'ecarte en deux murs face a face
			return Vector3(pit_center.x + sg * (pit_r * 0.75 + absf(dx) * 0.35), 0, sp.z)
		"rush":
			return Vector3(pit_center.x + sg * 0.35, 0, sp.z + randf_range(-0.05, 0.05))
		"circle":
			var k := float(pit_members.find(i)) / maxf(pit_members.size(), 1.0)
			var ring := pit_r * (0.45 + 0.4 * fmod(k * 3.7, 1.0))
			var a := k * TAU + pit_t * 1.6
			return pit_center + Vector3(cos(a) * ring, 0, sin(a) * ring)
	return sp


func _pit_update(delta: float, e: float, buildup: bool) -> void:
	last_e = e
	pit_cd = maxf(pit_cd - delta, 0.0)
	build_t = build_t + delta if buildup else 0.0
	if pit_mode == "" and buildup and build_t > 3.0 and e > 0.7 and pit_cd <= 0.0 and randf() < delta * 0.5:
		_start_pit("wall")
	if pit_mode == "":
		return
	pit_t += delta
	match pit_mode:
		"wall":
			if not buildup and pit_t > 12.0:
				pit_mode = ""
		"rush":
			if pit_t > 1.6:
				pit_mode = "circle"
				pit_t = 0.0
		"circle":
			if pit_t > 10.0:
				pit_mode = ""
				pit_cd = 40.0


const VARIANTS := ["hair_long", "cap", "visor", "bun", "mohawk", "hood", "bag"]


func _hide(i: int) -> void:
	for k in ["torso", "hips", "head", "hair"] + VARIANTS:
		mm[k].set_instance_transform(i, hidden_xf)
	for k in ["uarm", "farm", "thigh", "shin", "shoe"]:
		mm[k].set_instance_transform(i * 2, hidden_xf)
		mm[k].set_instance_transform(i * 2 + 1, hidden_xf)


var frame := 0


func update(delta: float, e: float, beat: float, playing: bool, ratio: float, buildup: bool) -> void:
	t += delta
	frame += 1
	burst = maxf(burst - delta, 0.0)
	_pit_update(delta, e if playing else 0.0, buildup and playing)
	var want := int(round(people.size() * clampf(ratio, 0.15, 1.0)))
	for i in people.size():
		var p: Dictionary = people[i]
		p.here = i < want
		var target: Vector3 = p.spot if p.here else door
		var sp_mult := 1.0
		if pit_mode != "" and p.here and i in pit_members:
			target = _pit_target(i, p)
			sp_mult = 3.5 if pit_mode == "rush" else (2.2 if pit_mode == "circle" else 1.4)
		var d: Vector3 = target - p.cur
		var walking := d.length() > 0.05
		if walking:
			p.cur += d.normalized() * minf(d.length(), p.speed * sp_mult * delta)
			p.walk += delta * p.speed * 5.0
		if not p.here and not walking:
			if not p.get("hidden", false):
				_hide(i)
				p.hidden = true
			continue
		p.hidden = false
		# LOD : le fond de la foule est anime une image sur deux
		if not walking and ((i >= 140 and (i + frame) % 2 == 0) or (i >= 320 and (i + frame) % 3 != 0)):
			continue
		_pose(i, p, e, beat, playing, buildup, walking, d)


func _pose(i: int, p: Dictionary, e: float, beat: float, playing: bool, buildup: bool, walking: bool, d: Vector3) -> void:
	var ph := fposmod(beat + p.off, 1.0)
	var pulse := pow(1.0 - ph, 3.0)
	var look_dir: Vector3 = d if walking else Vector3(0, 0, stage_z) - p.cur
	look_dir.y = 0
	var yaw := Basis.looking_at(look_dir.normalized() if look_dir.length() > 0.01 else Vector3.FORWARD, Vector3.UP)
	var fwd := yaw * Vector3.FORWARD
	var right := yaw * Vector3.RIGHT
	var up := Vector3.UP
	var y := 0.0
	var crouch := 0.05
	var tilt := 0.0
	var side := 0.0
	var arm := [0.2, 0.2]   # levee de bras (0 = bas, PI = haut)
	var elbow := [0.25, 0.25]
	var spread := 0.2
	var leg_swing := 0.0
	var head_nod := 0.0
	var lively := playing and not walking
	if walking:
		leg_swing = sin(p.walk) * 0.5
		arm = [0.3 * sin(p.walk + PI), 0.3 * sin(p.walk)]
		y = absf(sin(p.walk)) * 0.03
	elif not lively or e < 0.22:
		side = sin(t * 1.2 + p.seed) * 0.04
		arm = [0.1, 0.1]
		crouch = 0.03
	elif burst > 0.0:
		var k := burst / 2.2
		var hop := absf(sin(ph * PI))
		y = hop * (0.3 + 0.35 * k) * p.amp
		crouch = (1.0 - hop) * 0.45
		arm = [2.8 + sin(t * 9.0 + p.seed) * 0.2, 2.8 + cos(t * 9.0 + p.seed) * 0.2]
		elbow = [0.15, 0.15]
		spread = 0.5
	elif buildup:
		var clap := absf(sin(ph * PI))
		y = clap * 0.04
		arm = [2.85, 2.85]
		elbow = [0.3, 0.3]
		spread = 0.05 + 0.3 * clap
	else:
		match int(p.style):
			JUMP:
				var hop := absf(sin(ph * PI))
				y = hop * 0.32 * e * e * p.amp
				crouch = (1.0 - hop) * 0.35 * e
				if e > 0.6:
					arm = [2.5 + 0.4 * pulse, 2.5 + 0.4 * pulse]
					elbow = [0.2, 0.2]
			HEADBANG:
				crouch = 0.15 + 0.15 * absf(sin(ph * PI)) * e
				tilt = 0.15 + sin(ph * TAU) * 0.12 * e
				head_nod = sin(ph * TAU) * 0.5 * e
				arm = [0.5, 0.5]
				elbow = [1.2, 1.2]
			FIST:
				crouch = 0.1 + 0.15 * (1.0 - absf(sin(ph * PI))) * e
				arm = [0.5, 1.9 + 0.9 * pulse * e]
				elbow = [1.4, 0.2 + 0.6 * (1.0 - pulse)]
			WAVE:
				side = sin(beat * PI * 0.5 + p.seed) * 0.12 * e
				crouch = 0.08 + 0.1 * absf(sin(ph * PI)) * e
				if e > 0.45:
					arm = [2.7 + 0.3 * sin(t * 3.0 + p.seed), 2.7 + 0.3 * sin(t * 3.0 + p.seed + 1.0)]
					elbow = [0.3, 0.3]
					spread = 0.5
			SHUFFLE:
				side = sin(ph * TAU) * 0.15 * e
				leg_swing = sin(ph * TAU) * 0.4 * e
				crouch = 0.12
				arm = [0.6 + 0.3 * sin(ph * TAU), 0.6 - 0.3 * sin(ph * TAU)]
				elbow = [1.0, 1.0]
	var sc: float = p.scale
	var a := crouch
	var hip_h := (THIGH + SHIN) * cos(a) * sc + 0.08
	var P: Vector3 = p.cur + right * side + up * (hip_h + y)
	var tb := yaw * Basis(Vector3.RIGHT, -tilt)
	var xs := Basis().scaled(Vector3.ONE * sc)
	var pw: float = p.get("w", 1.0)
	var bs := Basis().scaled(Vector3(sc * pw, sc, sc * lerpf(1.0, pw, 0.6)))
	mm.hips.set_instance_transform(i, Transform3D(yaw * bs, P))
	mm.torso.set_instance_transform(i, Transform3D(tb * bs, P + tb * Vector3(0, 0.36, 0) * sc))
	var hb := tb * Basis(Vector3.RIGHT, -head_nod)
	var hpos := P + tb * Vector3(0, 0.8, 0) * sc
	mm.head.set_instance_transform(i, Transform3D(hb * xs, hpos))
	var ht: int = p.get("ht", 0)
	mm.hair.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.03, 0.01) * sc) if ht in [0, 1, 3] else hidden_xf)
	match ht:
		1: mm.hair_long.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, -0.1, 0.085) * sc))
		2:
			mm.cap.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.035, 0.0) * sc))
			mm.visor.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.04, -0.15) * sc))
		3: mm.bun.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.1, 0.09) * sc))
		4: mm.mohawk.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.13, 0.01) * sc))
		6: mm.hood.set_instance_transform(i, Transform3D(hb * xs, hpos + hb * Vector3(0, 0.02, 0.05) * sc))
	if p.get("bag", false):
		mm.bag.set_instance_transform(i, Transform3D(tb * xs, P + tb * Vector3(0, 0.42, 0.17 * pw) * sc))
	# Jambes
	for s in 2:
		var sg := -1.0 if s == 0 else 1.0
		var sw := leg_swing * (1.0 if s == 0 else -1.0)
		var J := P + right * 0.1 * sg * sc - up * 0.06
		var la := a + sw
		var d1 := (-up * cos(la) + fwd * sin(la)).normalized()
		var K := J + d1 * THIGH * sc
		var lb := a + maxf(-sw, 0.0) * 0.8
		var d2 := (-up * cos(lb) - fwd * sin(lb * 0.9)).normalized()
		var A := K + d2 * SHIN * sc
		mm.thigh.set_instance_transform(i * 2 + s, seg_xf(J, K, fwd))
		mm.shin.set_instance_transform(i * 2 + s, seg_xf(K, A, fwd))
		mm.shoe.set_instance_transform(i * 2 + s, Transform3D(yaw * xs, A + fwd * 0.05 - up * 0.01))
		# Bras
		var ang: float = arm[s]
		var S := P + tb * Vector3(0.21 * sg, 0.6, 0) * sc
		var lat := sin(spread) * (1.0 if ang < 1.5 else 0.6)
		var u: Vector3 = (right * sg * lat + Vector3(0, -cos(ang), 0) + fwd * sin(ang) * 0.35).normalized()
		var E := S + u * UARM * sc
		var bend: float = elbow[s]
		var f: Vector3 = (u * cos(bend) + (fwd if ang < 1.5 else up) * sin(bend)).normalized()
		var H := E + f * FARM * sc
		mm.uarm.set_instance_transform(i * 2 + s, seg_xf(S, E, fwd))
		mm.farm.set_instance_transform(i * 2 + s, seg_xf(E, H, fwd))


# ---------- Public de fond (anime par le GPU) ----------

const FAR_SHADER := """
shader_type spatial;
uniform float beat = 0.0;
uniform float energy = 0.5;
uniform vec3 rim_col = vec3(1.0, 0.2, 0.3);
varying vec3 col;
varying float arm;
void vertex() {
	float id = float(INSTANCE_ID);
	float ph = fract(beat + fract(id * 0.618) * 0.18);
	float hop = abs(sin(ph * 3.14159)) * 0.28 * energy * energy * (0.6 + fract(id * 0.37) * 0.8);
	float sway = sin(TIME * 1.3 + id) * 0.04 * (1.0 - energy);
	arm = COLOR.r;
	if (COLOR.r > 0.5) {
		// bras : leves selon l'energie, ils pompent sur le temps
		float up = step(fract(id * 0.1371), energy * 0.85 - 0.05);
		float pump = 0.75 + 0.25 * cos(ph * 6.28318);
		float t = clamp((VERTEX.y - 1.3) / 0.75, 0.0, 1.0);
		VERTEX.y = mix(1.3, 1.3 + 0.75 * pump, t) * up + 1.3 * (1.0 - up);
		VERTEX.x *= mix(1.0, 1.0 + 0.6 * t * fract(id * 0.53), up);
	}
	VERTEX.y += hop;
	VERTEX.x += sway * VERTEX.y;
	col = INSTANCE_CUSTOM.rgb;
	if (VERTEX.y > 1.45 + hop && arm < 0.5) { col = mix(vec3(0.8, 0.6, 0.45), vec3(0.3, 0.2, 0.15), fract(id * 0.71)); }
}
void fragment() {
	ALBEDO = col;
	ROUGHNESS = 0.85;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = rim_col * rim * (0.25 + energy * 0.9) + col * 0.06;
}
"""

var far_mat: ShaderMaterial
var human_mat: ShaderMaterial

## Foule lointaine en vrais petits personnages, animes entierement par la carte graphique.
## COLOR.r du sommet = partie du corps : 0 torse, 1 tete, 2 bras G, 3 bras D, 4 jambe G, 5 jambe D
const HUMAN_SHADER := """
shader_type spatial;
uniform float beat = 0.0;
uniform float energy = 0.5;
uniform float burst = 0.0;
uniform vec3 rim_col = vec3(1.0, 0.2, 0.3);
varying vec3 col;

vec3 rot_x(vec3 v, vec3 piv, float a) {
	v -= piv;
	float c = cos(a), s = sin(a);
	return vec3(v.x, v.y * c - v.z * s, v.y * s + v.z * c) + piv;
}
vec3 rot_z(vec3 v, vec3 piv, float a) {
	v -= piv;
	float c = cos(a), s = sin(a);
	return vec3(v.x * c - v.y * s, v.x * s + v.y * c, v.z) + piv;
}
float h1(float n) { return fract(sin(n * 127.1) * 43758.5453); }

void vertex() {
	float id = float(INSTANCE_ID);
	int part = int(COLOR.r * 10.0 + 0.5);
	float e = clamp(energy + burst * 0.4, 0.0, 1.0);
	float ph = fract(beat + h1(id) * 0.15);
	float kick = abs(sin(ph * 3.14159));
	float style = floor(h1(id + 3.1) * 4.0);
	float t2 = TIME * (0.9 + h1(id + 7.0) * 0.4) + id;
	vec3 v = VERTEX;
	// bras
	float up = step(h1(id + 11.0), e * 0.85 - 0.05 + burst * 0.5);
	if (part == 2 || part == 3) {
		float side = part == 2 ? -1.0 : 1.0;
		vec3 sh = vec3(0.21 * side, 1.43, 0.0);
		float lift = 0.15;
		float fwd = 0.25;
		if (style < 0.5) { lift = up * (2.6 + 0.35 * cos(ph * 6.2832)); }
		else if (style < 1.5) { fwd = 0.5 + 0.2 * kick * e; }
		else if (style < 2.5) { lift = 0.5 + 0.35 * sin(t2 * 2.0 + side); fwd = 0.4; }
		else { lift = (part == 3 ? up * (2.4 + 0.5 * cos(ph * 6.2832)) : 0.2); fwd = 0.6; }
		v = rot_x(v, sh, -fwd);
		v = rot_z(v, sh, side * lift);
	}
	// jambes : petits pas et flexion
	if (part == 4 || part == 5) {
		float side = part == 4 ? -1.0 : 1.0;
		vec3 hip = vec3(0.09 * side, 0.88, 0.0);
		float step_a = sin(ph * 6.2832 + side * 1.57) * 0.22 * e * (style > 1.5 && style < 2.5 ? 1.0 : 0.4);
		v = rot_x(v, hip, step_a);
	}
	// tete
	if (part == 1) {
		float nod = (style > 0.5 && style < 1.5 ? 0.55 : 0.18) * e * kick;
		v = rot_x(v, vec3(0.0, 1.52, 0.0), nod);
	}
	// buste penche (headbang) pour le haut du corps
	if (part <= 3 && style > 0.5 && style < 1.5) {
		v = rot_x(v, vec3(0.0, 0.95, 0.0), 0.35 * e * kick);
	}
	// balancement et saut
	float hop = kick * (style < 0.5 ? 0.22 : 0.07) * e * e + burst * 0.15 * kick;
	if (part >= 4) { hop *= 0.6; }
	v.y += hop;
	v.x += sin(t2 * 1.3) * 0.05 * (v.y / 1.7) * (0.4 + (1.0 - e));
	VERTEX = v;
	vec3 skin = mix(vec3(0.95, 0.75, 0.6), vec3(0.35, 0.22, 0.14), h1(id + 21.0));
	vec3 pants = mix(vec3(0.05), vec3(0.2, 0.22, 0.3), h1(id + 33.0));
	col = INSTANCE_CUSTOM.rgb;
	if (part == 1) { col = skin; }
	else if (part >= 4) { col = pants; }
	else if ((part == 2 || part == 3) && h1(id + 41.0) < 0.35) { col = skin; }
}
void fragment() {
	ALBEDO = col;
	ROUGHNESS = 0.85;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = rim_col * rim * (0.25 + energy * 0.9) + col * 0.06;
}
"""


func _human_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var torso := BoxMesh.new()
	torso.size = Vector3(0.36, 0.55, 0.2)
	var hips := BoxMesh.new()
	hips.size = Vector3(0.32, 0.16, 0.2)
	var head := SphereMesh.new()
	head.radius = 0.11
	head.height = 0.24
	head.radial_segments = 7
	head.rings = 4
	var arm := BoxMesh.new()
	arm.size = Vector3(0.09, 0.62, 0.09)
	var leg := BoxMesh.new()
	leg.size = Vector3(0.12, 0.88, 0.13)
	_append(st, torso, Transform3D(Basis(), Vector3(0, 1.2, 0)), Color(0.0, 0, 0))
	_append(st, hips, Transform3D(Basis(), Vector3(0, 0.9, 0)), Color(0.0, 0, 0))
	_append(st, head, Transform3D(Basis(), Vector3(0, 1.62, 0)), Color(0.1, 0, 0))
	_append(st, arm, Transform3D(Basis(), Vector3(-0.23, 1.13, 0)), Color(0.2, 0, 0))
	_append(st, arm, Transform3D(Basis(), Vector3(0.23, 1.13, 0)), Color(0.3, 0, 0))
	_append(st, leg, Transform3D(Basis(), Vector3(-0.09, 0.44, 0)), Color(0.4, 0, 0))
	_append(st, leg, Transform3D(Basis(), Vector3(0.09, 0.44, 0)), Color(0.5, 0, 0))
	st.generate_normals()
	return st.commit()


## Ajoute un maillage au SurfaceTool avec une couleur de sommet (marqueur bras / corps)
func _append(st: SurfaceTool, m: Mesh, xf: Transform3D, c: Color) -> void:
	var arr: Array = m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var tris := idx if idx.size() > 0 else PackedInt32Array(range(v.size()))
	for i in tris:
		st.set_color(c)
		st.add_vertex(xf * v[i])


var field_extent := Rect2()
var outdoor_field := false


func build_far(spots: PackedVector3Array, n: int, stage: float, area: Rect2, center: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var pts := PackedVector3Array()
	for p in spots:
		if pts.size() >= n:
			break
		pts.append(p)
	# Sol : densite max ~2.6 pers/m2 ; en plein air, le champ s'etend vers l'arriere
	var rest := n - pts.size()
	var depth := area.size.y - 1.0
	var z_start := area.position.y + 1.0
	var w := area.size.x
	var r0 := area.size.x * 0.5 * 0.45
	var r1 := area.size.x * 0.5
	if rest > 0 and not center:
		var cap := w * depth * 2.6
		if rest > cap:
			if outdoor_field:
				# le public deborde : champ plus profond et un peu plus large
				w = minf(w * 1.6, w + 40.0)
				depth = rest / (w * 2.6)
			else:
				rest = int(cap)
		field_extent = Rect2(-w * 0.5, z_start, w, depth)
	elif rest > 0 and center:
		var cap2 := PI * (r1 * r1 - r0 * r0) * 2.6
		rest = mini(rest, int(cap2))
	for k in rest:
		var p: Vector3
		if center:
			var a := rng.randf() * TAU
			var r := sqrt(lerpf(r0 * r0, r1 * r1, rng.randf()))
			p = Vector3(cos(a) * r, 0, sin(a) * r)
		else:
			# un peu plus serre devant
			p = Vector3(-w * 0.5 + rng.randf() * w, 0, z_start + pow(rng.randf(), 1.15) * depth)
		pts.append(p)
	var body := CapsuleMesh.new()
	body.radius = 0.24
	body.height = 1.5
	body.radial_segments = 6
	body.rings = 1
	var arr := body.get_mesh_arrays()
	# tete : on ajoute une sphere au maillage du corps
	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.26
	head.radial_segments = 6
	head.rings = 3
	var arm_box := BoxMesh.new()
	arm_box.size = Vector3(0.09, 0.75, 0.09)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0, 0, 0))
	_append(st, body, Transform3D(Basis(), Vector3(0, 0.75, 0)), Color(0, 0, 0))
	_append(st, head, Transform3D(Basis(), Vector3(0, 1.62, 0)), Color(0, 0, 0))
	for sx in [-0.2, 0.2]:
		_append(st, arm_box, Transform3D(Basis(), Vector3(sx, 1.675, 0)), Color(1, 0, 0))
	st.generate_normals()
	var mesh := st.commit()
	far_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = FAR_SHADER
	far_mat.shader = sh
	mesh.surface_set_material(0, far_mat)
	# les plus proches de la scene deviennent de vrais personnages animes, les tres lointains restent simplifies
	var stage_pt := Vector3(0, 0, stage)
	var sorted_pts := Array(pts)
	sorted_pts.sort_custom(func(a, b): return a.distance_squared_to(stage_pt) < b.distance_squared_to(stage_pt))
	var q: int = Game.quality
	var n_h := mini(sorted_pts.size(), [8000, 20000, 45000][q])
	var groups := [sorted_pts.slice(0, n_h), sorted_pts.slice(n_h)]
	human_mat = ShaderMaterial.new()
	var hsh := Shader.new()
	hsh.code = HUMAN_SHADER
	human_mat.shader = hsh
	var hmesh := _human_mesh()
	hmesh.surface_set_material(0, human_mat)
	for gi in 2:
		var g: Array = groups[gi]
		if g.is_empty():
			continue
		var mmf := MultiMesh.new()
		mmf.transform_format = MultiMesh.TRANSFORM_3D
		mmf.use_custom_data = true
		mmf.mesh = hmesh if gi == 0 else mesh
		mmf.instance_count = g.size()
		for i in g.size():
			var p: Vector3 = g[i]
			var look := stage_pt - p
			look.y = 0
			var b := Basis.looking_at(look.normalized() if look.length() > 0.1 else Vector3.FORWARD, Vector3.UP).scaled(Vector3.ONE * rng.randf_range(0.9, 1.08))
			mmf.set_instance_transform(i, Transform3D(b, p))
			var c := Color.from_hsv(rng.randf(), rng.randf_range(0.2, 0.8), rng.randf_range(0.1, 0.6))
			var rs := rng.randf()
			if rs < 0.38:
				c = Color(0.05, 0.05, 0.06)
			elif rs < 0.48:
				c = Color(0.85, 0.85, 0.83)
			mmf.set_instance_custom_data(i, c)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mmf
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


func set_far_rim(c: Color) -> void:
	for m in [far_mat, human_mat]:
		if m:
			m.set_shader_parameter("rim_col", Vector3(c.r, c.g, c.b))


func set_far_beat(beat: float, energy: float) -> void:
	for m in [far_mat, human_mat]:
		if m:
			m.set_shader_parameter("beat", beat)
			m.set_shader_parameter("energy", energy)
	if human_mat:
		human_mat.set_shader_parameter("burst", clampf(burst / 2.2, 0.0, 1.0))
