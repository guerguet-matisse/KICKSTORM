class_name DJModel
extends Node3D
## Humanoide personnalisable (avatar du joueur, rivaux, manager) avec bras en IK.

const SKINS := [Color(0.95, 0.78, 0.62), Color(0.82, 0.6, 0.45), Color(0.55, 0.38, 0.25), Color(0.32, 0.21, 0.15)]
const HAIR_COLS := [Color(0.05, 0.04, 0.03), Color(0.3, 0.17, 0.07), Color(0.8, 0.65, 0.3), Color(0.6, 0.1, 0.05), Color(0.95, 0.95, 0.95), Color(1, 0.2, 0.6), Color(0.1, 0.5, 1.0), Color(0.2, 1, 0.4)]
const CLOTH_COLS := [Color(0.04, 0.04, 0.05), Color(0.9, 0.9, 0.9), Color(0.6, 0.05, 0.05), Color(0.1, 0.15, 0.4), Color(0.15, 0.3, 0.1), Color(0.5, 0.45, 0.4), Color(1, 0.4, 0.0), Color(0.5, 0.1, 0.6)]
const NEON := [Color(1, 0.2, 0.35), Color(0.1, 0.6, 1.0), Color(0.2, 1, 0.3), Color(1, 0.85, 0.1), Color(0.9, 0.1, 0.9), Color(1, 0.45, 0.0), Color(0.1, 1, 1), Color(1, 1, 1)]
const HAIR_STYLES := ["Court", "Long", "Casquette", "Crête", "Rasé", "Capuche"]
const TOPS := ["T-shirt", "Sweat", "Débardeur"]

var parts := {}
var av: Dictionary
var accent := Color(1, 0.2, 0.35)
var layer := 2
var hand := [Vector3.ZERO, Vector3.ZERO]


const MASKS := ["Aucun", "Cagoule", "Masque LED", "Casque chromé", "Masque à gaz", "Crâne néon"]
const OUTFITS := ["Normale", "Costume lumineux", "Combinaison noire néon"]


static func default_avatar() -> Dictionary:
	return {"skin": 0, "hair": 2, "hair_col": 0, "top": 0, "top_col": 0, "pants_col": 3, "phones": 0, "glasses": false, "tattoo": false, "chain": false}


func _m(c: Color, emit := 0.0, metal := 0.0, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m


func _p(name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.layers = layer
	add_child(mi)
	parts[name] = mi
	return mi


func _sph(r: float, h := -1.0, hemi := false) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0 if h < 0 else h
	s.is_hemisphere = hemi
	return s


func _box(v: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = v
	return b


func build(avatar: Dictionary, acc: Color, vis_layer := 2) -> void:
	av = avatar
	accent = acc
	layer = vis_layer
	for c in get_children():
		c.queue_free()
	parts.clear()
	var skin := _m(SKINS[av.skin], 0.0, 0.0, 0.6)
	var cloth := _m(CLOTH_COLS[av.top_col], 0.0, 0.0, 0.9)
	var pants := _m(CLOTH_COLS[av.pants_col], 0.0, 0.0, 0.9)
	match int(av.get("outfit", 0)):
		1:
			cloth = _m(accent.lerp(Color.WHITE, 0.2), 2.2, 0.0, 0.4)
			pants = _m(accent.darkened(0.3), 1.2, 0.0, 0.4)
		2:
			cloth = _m(Color(0.02, 0.02, 0.025), 0.0, 0.3, 0.3)
			pants = _m(Color(0.02, 0.02, 0.025), 0.0, 0.3, 0.3)
	var hair := _m(HAIR_COLS[av.hair_col], 0.0, 0.0, 0.7)
	var phones_col: Color = Color(0.03, 0.03, 0.035) if av.phones == 0 else CLOTH_COLS[av.phones]
	_p("torso", BodyMesh.torso(1.08 if av.top != 2 else 1.0), cloth)
	_p("hips", _box(Vector3(0.36, 0.2, 0.22)), pants)
	var face := skin.duplicate() as StandardMaterial3D
	face.albedo_texture = BodyMesh.face_texture()
	_p("head", BodyMesh.head(), face).scale = Vector3.ONE * 1.1
	var covered := int(av.get("mask", 0)) in [1, 3, 4, 5]
	match -1 if covered else int(av.hair):
		0: _p("hair", _sph(0.137, 0.16, true), hair)
		1:
			_p("hair", _sph(0.14, 0.18, true), hair)
			_p("hair2", _box(Vector3(0.26, 0.3, 0.1)), hair)
		2:
			_p("hair", _sph(0.138, 0.15, true), cloth if av.top_col != av.hair_col else hair)
			_p("visor", _box(Vector3(0.2, 0.02, 0.14)), cloth)
		3: _p("hair", _box(Vector3(0.05, 0.12, 0.26)), hair)
		5: _p("hood", _sph(0.17, 0.3), cloth)
	if av.top == 1:
		_p("hood_back", _sph(0.15, 0.2), cloth)
	_p("phones", _headphones(), _m(phones_col, 0.0, 0.5, 0.35))
	if int(av.get("outfit", 0)) == 2:
		# bandes neon sur la combinaison
		var neon := _m(accent, 4.0)
		for k in 2:
			_p("neon%d" % k, _box(Vector3(0.03, 0.5, 0.02)), neon)
	match int(av.get("mask", 0)):
		1:
			_p("mask", _sph(0.155, 0.36), _m(Color(0.03, 0.03, 0.035), 0.0, 0.0, 0.95))
			_p("mask2", _box(Vector3(0.2, 0.045, 0.02)), skin)
		2:
			_p("mask", _box(Vector3(0.24, 0.28, 0.05)), _m(Color(0.02, 0.02, 0.02), 0.0, 0.4, 0.3))
			_p("mask2", _box(Vector3(0.2, 0.05, 0.01)), _m(accent, 6.0))
		3:
			_p("mask", _sph(0.17, 0.36), _m(Color(0.85, 0.85, 0.9), 0.0, 1.0, 0.08))
			_p("mask2", _box(Vector3(0.24, 0.1, 0.02)), _m(Color(0.01, 0.01, 0.01), 0.0, 0.6, 0.05))
		4:
			_p("mask", _sph(0.16, 0.34), _m(Color(0.12, 0.12, 0.1), 0.0, 0.1, 0.8))
			_p("mask2", _box(Vector3(0.09, 0.09, 0.09)), _m(Color(0.25, 0.25, 0.22), 0.0, 0.7, 0.4))
		5:
			_p("mask", _sph(0.155, 0.34), _m(Color(0.9, 0.9, 0.85), 0.6, 0.0, 0.6))
			_p("mask2", _box(Vector3(0.18, 0.05, 0.02)), _m(accent, 6.0))
	if av.glasses:
		_p("glasses", _box(Vector3(0.22, 0.05, 0.03)), _m(Color(0.02, 0.02, 0.02), 0.0, 0.9, 0.1))
	if av.chain:
		_p("chain", _torus(0.09, 0.11), _m(Color(1, 0.8, 0.2), 0.3, 1.0, 0.2))
	var arm_mat: Material = skin if av.top == 2 or av.top == 0 else cloth
	var up_mat: Material = skin if av.top == 2 else cloth
	for s in 2:
		_p("uarm%d" % s, BodyMesh.limb(0.065, 0.055, 0.31), up_mat)
		_p("farm%d" % s, BodyMesh.limb(0.055, 0.045, 0.3), arm_mat)
		_p("hand%d" % s, BodyMesh.hand(), skin)
		if av.tattoo and arm_mat == skin:
			_p("tat%d" % s, Crowd._cap(0.054, 0.2), _m(Color(0.05, 0.08, 0.15)))
		_p("thigh%d" % s, BodyMesh.limb(0.095, 0.07, 0.47), pants)
		_p("shin%d" % s, BodyMesh.limb(0.07, 0.055, 0.47), pants)
		_p("shoe%d" % s, _box(Vector3(0.12, 0.09, 0.26)), _m(Color(0.9, 0.9, 0.9) if av.top_col == 0 else Color(0.04, 0.04, 0.04)))


## Casque : arceau au-dessus de la tete (d'une oreille a l'autre) + 2 ecouteurs
func _headphones() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := BoxMesh.new()
	seg.size = Vector3(0.035, 0.022, 0.045)
	var r := 0.185
	for k in 13:
		var a := lerpf(0.12, PI - 0.12, k / 12.0)
		var pos := Vector3(cos(a) * r, sin(a) * r + 0.01, 0.0)
		st.append_from(seg, 0, Transform3D(Basis(Vector3.BACK, a + PI / 2), pos))
	var cup := CylinderMesh.new()
	cup.top_radius = 0.06
	cup.bottom_radius = 0.06
	cup.height = 0.045
	cup.radial_segments = 14
	for sx in [-1.0, 1.0]:
		st.append_from(cup, 0, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(sx * 0.165, -0.01, 0.0)))
	st.generate_normals()
	return st.commit()


func _torus(a: float, b: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = a
	t.outer_radius = b
	return t


static func ik(S: Vector3, T: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var d := clampf(S.distance_to(T), 0.05, l1 + l2 - 0.001)
	var dir := (T - S).normalized()
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h := sqrt(maxf(l1 * l1 - a * a, 0.0))
	var perp := (pole - dir * pole.dot(dir)).normalized()
	return S + dir * a + perp * h


func _sp(name: String, xf: Transform3D) -> void:
	if parts.has(name):
		(parts[name] as Node3D).global_transform = xf


## feet : position au sol (monde). yaw : orientation (radians, 0 = regarde +Z).
func pose(delta: float, feet: Vector3, yaw_a: float, targets: Array, pulse: float, e: float, crouch := 0.0, fx := {}) -> void:
	var up := Vector3.UP
	var lift: float = fx.get("lift", 0.0)
	var feet_ground := feet
	feet = feet + up * lift
	var yaw := Basis(up, yaw_a)
	var fwd := yaw * Vector3(0, 0, 1)
	var right := yaw * Vector3(-1, 0, 0)
	var bounce := pulse * 0.05 * (0.3 + e) + crouch
	var P := feet + up * (1.03 - bounce)
	var tilt := 0.12 + pulse * 0.08 * e + float(fx.get("tilt", 0.0))
	var tb := Basis(up, yaw_a + PI) * Basis(Vector3.RIGHT, -tilt)
	var yb := Basis(up, yaw_a + PI)
	_sp("hips", Transform3D(yb, P))
	_sp("torso", Transform3D(tb, P + tb * Vector3(0, 0.4, 0)))
	_sp("logo", Transform3D(tb, P + tb * Vector3(0, 0.45, -0.2)))
	_sp("chain", Transform3D(tb * Basis(Vector3.RIGHT, PI / 2), P + tb * Vector3(0, 0.62, -0.12)))
	var nod := pulse * 0.3 * (0.3 + e) * float(fx.get("nod", 1.0))
	var hb := tb * Basis(Vector3.RIGHT, -nod)
	var hp := P + tb * Vector3(0, 0.9, 0)
	_sp("head", Transform3D(hb.scaled(Vector3.ONE * 1.1), hp))
	_sp("hair", Transform3D(hb, hp + hb * Vector3(0, 0.03 if av.hair != 3 else 0.14, 0.01)))
	_sp("hair2", Transform3D(hb, hp + hb * Vector3(0, -0.08, 0.1)))
	_sp("visor", Transform3D(hb, hp + hb * Vector3(0, 0.05, -0.16)))
	_sp("hood", Transform3D(hb, hp + hb * Vector3(0, 0.03, 0.04)))
	_sp("hood_back", Transform3D(tb, P + tb * Vector3(0, 0.72, 0.15)))
	_sp("glasses", Transform3D(hb, hp + hb * Vector3(0, 0.02, -0.12)))
	_sp("phones", Transform3D(hb, hp))
	_sp("mask", Transform3D(hb, hp + hb * (Vector3(0, 0.0, -0.135) if int(av.get("mask", 0)) == 2 else Vector3(0, 0.01, 0))))
	match int(av.get("mask", 0)):
		1: _sp("mask2", Transform3D(hb, hp + hb * Vector3(0, 0.03, -0.15)))
		4: _sp("mask2", Transform3D(hb, hp + hb * Vector3(0, -0.07, -0.17)))
		_: _sp("mask2", Transform3D(hb, hp + hb * Vector3(0, 0.03, -0.165 if int(av.get("mask", 0)) != 2 else -0.17)))
	_sp("neon0", Transform3D(tb, P + tb * Vector3(-0.1, 0.4, -0.13)))
	_sp("neon1", Transform3D(tb, P + tb * Vector3(0.1, 0.4, -0.13)))
	for s in 2:
		var sg := -1.0 if s == 0 else 1.0
		var J := P + yb * Vector3(0.1 * sg, -0.06, 0)
		var A := feet + yb * Vector3(0.12 * sg, 0.08, 0)
		var K := ik(J, A, 0.47, 0.47, fwd)
		_sp("thigh%d" % s, Crowd.seg_xf(J, K, fwd))
		_sp("shin%d" % s, Crowd.seg_xf(K, A, fwd))
		_sp("shoe%d" % s, Transform3D(yb, A + fwd * 0.05 - up * 0.04))
		hand[s] = (hand[s] as Vector3).lerp(targets[s], minf(delta * float(fx.get("arm_speed", 10.0)), 1.0))
		var S := P + tb * Vector3(0.24 * sg, 0.66, 0)
		var E := ik(S, hand[s], 0.31, 0.3, -up - right * sg * 0.6 - fwd * 0.2)
		var H: Vector3 = E + (hand[s] - E).normalized() * 0.3
		_sp("uarm%d" % s, Crowd.seg_xf(S, E, fwd))
		_sp("farm%d" % s, Crowd.seg_xf(E, H, fwd))
		_sp("hand%d" % s, Crowd.seg_xf(H, H + (H - E).normalized() * 0.09, fwd))
		_sp("tat%d" % s, Crowd.seg_xf(E, E.lerp(H, 0.6), fwd))
