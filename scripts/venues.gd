class_name Venues
extends RefCounted
## Decors des vraies salles et festivals (reconstitutions simplifiees).

const FLOOR_GRID := """
shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled;
uniform float bass = 0.0;
uniform float beat = 0.0;
uniform float tm = 0.0;
uniform float energy = 0.0;
uniform vec3 col : source_color = vec3(0.2, 0.5, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = abs(fract(wp.xz * 0.5) - 0.5);
	float line = smoothstep(0.47, 0.5, max(g.x, g.y));
	float wave = 0.5 + 0.5 * sin(length(wp.xz) * 0.8 - tm * 6.0);
	ALBEDO = col * line * (0.15 + bass * 1.5 * wave) * energy;
}
"""

const GLINTS := """
shader_type spatial;
render_mode unshaded, blend_add, cull_front, shadows_disabled, depth_draw_never;
uniform float tm = 0.0;
uniform float energy = 0.0;
uniform float bass = 0.0;
uniform float beat = 0.0;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	vec3 d = normalize(lp);
	float a = atan(d.z, d.x) + tm * 0.25;
	float e = asin(clamp(d.y, -1.0, 1.0));
	vec2 cell = vec2(a * 18.0, e * 18.0);
	vec2 f = fract(cell) - 0.5;
	float h = fract(sin(dot(floor(cell), vec2(12.9898, 78.233))) * 43758.5453);
	float dotv = smoothstep(0.12, 0.0, length(f)) * step(0.55, h);
	ALBEDO = vec3(1.0, 0.95, 0.9) * dotv * (0.4 + energy) * 2.0;
	ALPHA = dotv;
}
"""


static func _shader_mat(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = code
	m.shader = s
	return m


const PAL := {
	"rex": [[Color(1, 0.1, 0.15), Color(1, 1, 1)], [Color(1, 0.05, 0.1), Color(1, 0.55, 0.1)]],
	"crossclub": [[Color(1, 0.5, 0.05), Color(0.1, 0.9, 1)], [Color(1, 0.7, 0.2), Color(0.6, 0.1, 1)]],
	"tresor": [[Color(1, 1, 1), Color(1, 1, 1)], [Color(1, 1, 1), Color(1, 0.1, 0.1)]],
	"fabric": [[Color(0.15, 0.45, 1), Color(1, 1, 1)], [Color(0.1, 0.9, 1), Color(0.2, 0.3, 1)]],
	"razzmatazz": [[Color(1, 0.1, 0.6), Color(1, 1, 1)], [Color(1, 0.3, 0.8), Color(0.1, 0.9, 1)]],
	"berghain": [[Color(1, 1, 1), Color(1, 0.05, 0.05)], [Color(1, 0.05, 0.05), Color(1, 0.05, 0.05)], [Color(1, 1, 1), Color(1, 1, 1)]],
	"womb": [[Color(0.1, 0.9, 1), Color(1, 1, 1)], [Color(0.2, 0.3, 1), Color(1, 0.1, 0.8)]],
	"amnesia": [[Color(0.6, 0.15, 1), Color(1, 1, 1)], [Color(1, 0.1, 0.8), Color(0.1, 0.9, 1)]],
	"gashouder": [[Color(1, 0.7, 0.25), Color(1, 1, 1)], [Color(1, 0.45, 0.05), Color(1, 0.1, 0.05)]],
	"printworks": [[Color(1, 0.95, 0.85), Color(1, 0.35, 0.05)], [Color(1, 1, 1), Color(1, 0.1, 0.1)]],
	"ziggo": [[Color(1, 0.05, 0.25), Color(1, 1, 1)], [Color(1, 0.1, 0.6), Color(1, 0.05, 0.1)]],
	"hartplaza": [[Color(0.2, 1, 0.5), Color(1, 1, 1)], [Color(0.1, 0.9, 1), Color(0.2, 1, 0.3)]],
	"dour": [[Color(1, 0.85, 0.1), Color(1, 0.1, 0.6)], [Color(1, 0.5, 0.05), Color(0.1, 0.9, 1)]],
	"awakenings": [[Color(1, 0.35, 0.05), Color(1, 0.05, 0.05)], [Color(1, 0.65, 0.2), Color(1, 1, 1)]],
	"monegros": [[Color(1, 0.55, 0.15), Color(0.55, 0.1, 1)], [Color(1, 0.75, 0.3), Color(1, 0.1, 0.6)]],
	"gelredome": [[Color(1, 0.0, 0.2), Color(1, 1, 1)], [Color(1, 0.05, 0.05), Color(1, 0.5, 0.05)]],
	"arena": [[Color(1, 1, 1), Color(1, 0.05, 0.1)], [Color(1, 1, 1), Color(0.1, 0.9, 1)], [Color(1, 0.05, 0.1), Color(1, 1, 1)]],
}


static func palettes(id: String) -> Array:
	return PAL.get(id, Club.PALETTES)


static func build(c: Club, id: String) -> void:
	_build(c, id)
	props(c, id)


static func _build(c: Club, id: String) -> void:
	match id:
		"rex": _rex(c)
		"crossclub": _cross(c)
		"tresor": _tresor(c)
		"fabric": _fabric(c)
		"razzmatazz": _razz(c)
		"berghain": _berghain(c)
		"womb": _womb(c)
		"amnesia": _amnesia(c)
		"gashouder": _gashouder(c)
		"printworks": _printworks(c)
		"ziggo": _ziggo(c)
		"hartplaza": _hartplaza(c)
		"dour": _dour(c)
		"awakenings": _awakenings(c)
		"monegros": _monegros(c)
		"gelredome": _gelredome(c)
		"arena": _arena(c)
		"fuse": _fuse(c)
		"bassiani": _bassiani(c)
		"dedge": _dedge(c)
		"patrick": _patrick(c)
		"sucriere": _sucriere(c)
		_: _rex(c)


const TILES := """
shader_type spatial;
uniform vec3 col : source_color = vec3(0.55, 0.7, 0.78);
uniform float tile = 0.25;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 n = abs(NORMAL);
	vec2 uv = n.y > 0.5 ? wp.xz : (n.x > 0.5 ? wp.zy : wp.xy);
	vec2 g = fract(uv / tile);
	float grout = step(g.x, 0.06) + step(g.y, 0.06);
	ALBEDO = mix(col, vec3(0.08), clamp(grout, 0.0, 1.0));
	ROUGHNESS = mix(0.15, 0.9, clamp(grout, 0.0, 1.0));
	METALLIC = 0.0;
}
"""


static func _floor(c: Club, m: Material) -> void:
	c._box(Vector3(c.size * 1.8, 0.2, c.size * 1.6), Vector3(0, -0.1, 0), m)


static func _area_front(c: Club, depth_mult := 0.55, width := -1.0) -> void:
	var w := width if width > 0.0 else c.size * 0.7
	var z0 := c.stage_z + 3.5
	c.crowd_area = Rect2(-w, z0, w * 2.0, c.size * depth_mult - z0)


static func _speaker_stack(c: Club, pos: Vector3, n := 3) -> void:
	var black := c._mat(Color(0.03, 0.03, 0.03), 0.0, 0.2, 0.6)
	for k in n:
		var b := c._box(Vector3(1.4, 1.1, 1.1), pos + Vector3(0, 0.55 + k * 1.12, 0), black)
		var cone := c._cyl(0.35, 0.05, Vector3(0, 0, 0.56), Mats.metal(Color(0.12, 0.12, 0.12)), b)
		cone.rotation.x = PI / 2


## Gradins en anneau (stade / arena). Ajoute du public de fond sur les marches.
static func _bowl(c: Club, rx: float, rz: float, tiers: int, h_step: float, d_step: float, skip_front: bool, col: Color, per_tier: int) -> void:
	var mat := c._mat(col, 0.0, 0.1, 0.7)
	var segs := 40
	for r in tiers:
		var ax := rx + r * d_step
		var az := rz + r * d_step
		var y := 0.4 + r * h_step
		for k in segs:
			var a := TAU * k / segs
			var dir := Vector3(cos(a), 0, sin(a))
			if skip_front and dir.z < -0.55:
				continue
			var p := Vector3(cos(a) * ax, y * 0.5, sin(a) * az + c.stage_z * (0.0 if c.center else 0.0))
			var len := TAU * maxf(ax, az) / segs * 1.05
			var seg := c._box(Vector3(len, y, d_step), p, mat)
			seg.rotation.y = -a + PI / 2
		# tribunes pleines : 2 rangs par gradin, un spectateur tous les 55 cm
		var seats := maxi(per_tier, int(TAU * maxf(ax, az) / 0.55))
		for row in 2:
			var off := d_step * (-0.22 if row == 0 else 0.22)
			for k in seats:
				var a := TAU * (k + 0.5 * row) / seats
				var dir := Vector3(cos(a), 0, sin(a))
				if skip_front and dir.z < -0.55:
					continue
				c.far_spots.append(Vector3(cos(a) * (ax + off), y, sin(a) * (az + off)))


static func _roof(c: Club, h: float, col := Color(0.04, 0.04, 0.05)) -> void:
	c.ceil_h = h
	c._box(Vector3(c.size * 2.4, 0.6, c.size * 2.2), Vector3(0, h, 0), c._mat(col))
	var tm := Mats.metal(Color(0.35, 0.35, 0.38))
	for k in 9:
		c._box(Vector3(c.size * 2.2, 0.5, 0.5), Vector3(0, h - 0.8, -c.size + k * c.size * 0.25), tm)


static func _skyline(c: Club, n: int, dist: float, hmax: float) -> void:
	for k in n:
		var a := c.rng.randf_range(PI * 1.1, PI * 1.9)
		var r := dist * c.rng.randf_range(1.0, 1.6)
		var h := c.rng.randf_range(10, hmax)
		var b := c._box(Vector3(c.rng.randf_range(6, 14), h, c.rng.randf_range(6, 14)), Vector3(cos(a) * r, h / 2 - 2, sin(a) * r), c._mat(Color(0.04, 0.045, 0.06), 0.0, 0.3, 0.4))
		for wv in 8:
			c._box(Vector3(0.8, 0.5, 0.05), Vector3(c.rng.randf_range(-2, 2), c.rng.randf_range(-h / 2 + 1, h / 2 - 1), 3.6), c._mat(Color(1, 0.85, 0.55), c.rng.randf_range(0.4, 2.5)), b)


static func _trees(c: Club, n: int, rmin: float, rmax: float, arc := TAU, start := 0.0) -> void:
	for i in n:
		var a := start + c.rng.randf() * arc
		var r := c.rng.randf_range(rmin, rmax)
		var tr := Node3D.new()
		tr.position = Vector3(cos(a) * r, 0, sin(a) * r)
		c.add_child(tr)
		c._cyl(0.3, 3.0, Vector3(0, 1.5, 0), Mats.wood(Color(0.2, 0.1, 0.04)), tr)
		var h := c.rng.randf_range(6, 11)
		c._cyl(0.0, h, Vector3(0, 3.0 + h / 2, 0), c._mat(Color(0.02, 0.07, 0.03)), tr, 2.0)


# ---------------------------------------------------------------- clubs

static func _rex(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.04, 0.03, 0.03), true))
	c._walls(3.8, c._mat(Color(0.03, 0.03, 0.035), 0.0, 0.0, 0.9))
	# plafond lumineux en grille
	for x in range(-5, 6):
		for z in range(-4, 6):
			c._box(Vector3(0.5, 0.04, 0.5), Vector3(x * 1.1, 3.55, c.stage_z + 4.0 + z * 1.1), c._mat(Color(1, 0.12, 0.15), 0.6))
	for x in [-3.5, 3.5]:
		c._box(Vector3(0.5, 3.8, 0.5), Vector3(x, 1.9, 2.5), c._mat(Color(0.05, 0.05, 0.05), 0.0, 0.5, 0.4))
	c._box(Vector3(0.8, 1.1, 6.0), Vector3(c.size * 0.8 - 1.2, 0.55, 2.0), c._mat(Color(0.08, 0.02, 0.02), 0.0, 0.4, 0.3))
	c._box(Vector3(0.82, 0.04, 6.02), Vector3(c.size * 0.8 - 1.2, 1.12, 2.0), c._mat(Color(1, 0.1, 0.15), 3.0))
	c._sign("REX CLUB", Vector3(0, 3.0, -c.size * 0.7 + 0.3), Color(1, 0.1, 0.15), 120)
	_area_front(c)


static func _cross(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.2, 0.18, 0.16)))
	c._walls(5.5, Mats.brick(Color(0.22, 0.1, 0.06)))
	var copper := Mats.metal(Color(0.7, 0.4, 0.2))
	var iron := Mats.metal(Color(0.3, 0.28, 0.26))
	# sculptures steampunk : engrenages qui tournent, tuyaux, ampoules
	for k in 10:
		var side := -1.0 if k % 2 == 0 else 1.0
		var g := Node3D.new()
		g.position = Vector3(side * (c.size * 0.8 - 0.3), c.rng.randf_range(1.5, 4.5), -c.size * 0.5 + k * c.size * 0.12)
		g.rotation.z = PI / 2
		c.add_child(g)
		var r := c.rng.randf_range(0.5, 1.3)
		var gear := c._cyl(r, 0.15, Vector3.ZERO, copper if k % 3 else iron, g)
		for t in 10:
			var tooth := c._box(Vector3(0.18, 0.15, 0.25), Vector3(cos(t * TAU / 10) * r, 0, sin(t * TAU / 10) * r), copper, gear)
			tooth.rotation.y = -t * TAU / 10
		c.spinners.append(gear)
	for k in 8:
		var pipe := c._cyl(0.12, c.size * 1.3, Vector3(-c.size * 0.6 + k * c.size * 0.17, 5.0, 0), copper)
		pipe.rotation.x = PI / 2
	for k in 20:
		c._sphere(0.07, Vector3(c.rng.randf_range(-c.size * 0.7, c.size * 0.7), 4.6, c.rng.randf_range(-c.size * 0.5, c.size * 0.6)), c._mat(Color.from_hsv(c.rng.randf(), 0.8, 1.0), 5.0))
	_area_front(c)


static func _tresor(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.12, 0.12, 0.12)))
	c._walls(3.2, Mats.concrete(Color(0.15, 0.15, 0.15)))
	c.fog_base += 0.03
	var steel := Mats.metal(Color(0.25, 0.25, 0.27))
	# grilles d'acier
	for k in 40:
		c._box(Vector3(0.05, 3.2, 0.05), Vector3(-c.size * 0.79 + 0.3, 1.6, -c.size * 0.6 + k * c.size * 0.032), steel)
	# mur de coffres-forts
	for y in 6:
		for z in 14:
			var box := c._box(Vector3(0.1, 0.42, 0.62), Vector3(c.size * 0.8 - 0.25, 0.4 + y * 0.46, -c.size * 0.4 + z * 0.66), Mats.metal(Color(0.4, 0.38, 0.33)))
			c._cyl(0.04, 0.05, Vector3(-0.06, 0, 0.18), steel, box).rotation.z = PI / 2
	for k in 4:
		c._box(Vector3(0.6, 0.08, 0.08), Vector3(-6 + k * 4, 3.05, 3.0), c._mat(Color(1, 1, 1), 8.0))
	_area_front(c)


static func _fabric(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.1, 0.1, 0.11)))
	c._walls(5.5, Mats.brick(Color(0.33, 0.14, 0.09)), false)
	c.ceil_h = 6.5
	# voutes en brique (arches en berceau)
	var bm := Mats.brick(Color(0.3, 0.12, 0.08))
	var R := c.size * 0.27
	for k in 4:
		var cx := -c.size * 0.6 + k * c.size * 0.4
		for a in 12:
			var ang := PI * (a + 0.5) / 12.0
			var seg := c._box(Vector3(PI * R / 12.0 * 1.08, 0.4, c.size * 1.4), Vector3(cx + cos(ang) * R, 5.5 + sin(ang) * R * 0.5, 0), bm)
			seg.rotation.z = ang - PI / 2
	# sol vibrant (bodysonic) : grille qui pulse avec les basses
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(c.size * 1.4, c.size * 1.0)
	g.mesh = pm
	var fm := _shader_mat(FLOOR_GRID)
	fm.set_shader_parameter("col", Color(0.2, 0.5, 1.0))
	g.material_override = fm
	g.position = Vector3(0, 0.02, c.stage_z + c.size * 0.4)
	c.add_child(g)
	c.pulse_mats.append(fm)
	_area_front(c)


static func _razz(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.05, 0.04, 0.05), true))
	c._walls(10.0, Mats.metal(Color(0.18, 0.17, 0.18)))
	var rail := Mats.metal(Color(0.4, 0.4, 0.42))
	for s in [-1, 1]:
		c._box(Vector3(3.0, 0.3, c.size * 1.2), Vector3(s * (c.size * 0.8 - 1.5), 4.5, 0), Mats.concrete(Color(0.2, 0.2, 0.2)))
		c._box(Vector3(0.06, 1.0, c.size * 1.2), Vector3(s * (c.size * 0.8 - 3.0), 5.1, 0), rail)
		for k in 30:
			c.far_spots.append(Vector3(s * (c.size * 0.8 - 2.0 + c.rng.randf_range(-0.6, 0.6)), 4.65, -c.size * 0.4 + k * c.size * 0.035))
	for x in [-1, 1]:
		for z in 3:
			c._box(Vector3(0.6, 10, 0.6), Vector3(x * c.size * 0.35, 5, -2 + z * c.size * 0.3), Mats.concrete(Color(0.3, 0.3, 0.3)))
	c._sign("RAZZMATAZZ", Vector3(0, 8.0, -c.size * 0.7 + 0.3), c.venue.color, 200)
	_area_front(c)


static func _berghain(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.2, 0.2, 0.2)))
	c._walls(18.0, Mats.concrete(Color(0.28, 0.28, 0.27)))
	var steel := Mats.metal(Color(0.2, 0.2, 0.22))
	# piliers d'acier apparents
	for x in [-1, 1]:
		for z in 4:
			var px: float = x * c.size * 0.4
			var pz := -c.size * 0.45 + z * c.size * 0.3
			c._box(Vector3(0.6, 18, 0.15), Vector3(px, 9, pz), steel)
			c._box(Vector3(0.15, 18, 0.6), Vector3(px, 9, pz), steel)
	# l'unique barre de lumiere qui traverse la salle
	c._box(Vector3(c.size * 1.5, 0.25, 0.25), Vector3(0, 9.5, c.stage_z + 8.0), c._mat(Color(1, 0.95, 0.9), 2.0))
	# fenetres du Panorama Bar en hauteur
	for k in 5:
		c._box(Vector3(2.4, 3.0, 0.1), Vector3(-6 + k * 3.0, 13.5, -c.size * 0.7 + 0.3), c._mat(Color(1, 0.7, 0.4), 1.2))
	for s in [-1, 1]:
		_speaker_stack(c, Vector3(s * (c.stage_w * 0.5 + 1.5), 1.2, c.stage_z + 1.0), 4)
	_area_front(c)


static func _womb(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.03, 0.03, 0.05), true))
	c._walls(12.0, c._mat(Color(0.05, 0.05, 0.08), 0.0, 0.2, 0.6))
	for lvl in 3:
		var y := 3.8 + lvl * 2.8
		for s in [-1, 1]:
			c._box(Vector3(2.2, 0.25, c.size * 1.0), Vector3(s * (c.size * 0.8 - 1.1), y, 1.0), Mats.metal(Color(0.15, 0.15, 0.18)))
			c._box(Vector3(0.05, 0.9, c.size * 1.0), Vector3(s * (c.size * 0.8 - 2.2), y + 0.55, 1.0), c._mat(c.venue.color, 1.5))
			for k in 14:
				c.far_spots.append(Vector3(s * (c.size * 0.8 - 1.2), y + 0.12, -c.size * 0.35 + k * c.size * 0.07))
	# boule a facettes geante
	var ball := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 1.3
	sp.height = 2.6
	sp.radial_segments = 24
	sp.rings = 12
	ball.mesh = sp
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.9, 0.9, 0.95)
	mm.metallic = 1.0
	mm.roughness = 0.05
	ball.material_override = mm
	ball.position = Vector3(0, 9.0, c.stage_z + 8.0)
	c.add_child(ball)
	c.spinners.append(ball)
	var gl := MeshInstance3D.new()
	var gs := SphereMesh.new()
	gs.radius = c.size * 0.75
	gs.height = c.size * 1.5
	gl.mesh = gs
	var gm := _shader_mat(GLINTS)
	gl.material_override = gm
	gl.position = ball.position
	c.add_child(gl)
	c.pulse_mats.append(gm)
	_area_front(c)


static func _amnesia(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.05, 0.03, 0.06), true))
	c._walls(11.0, c._mat(Color(0.08, 0.04, 0.1), 0.0, 0.2, 0.7))
	c.ceiling_co2 = true
	for s in [-1, 1]:
		c._box(Vector3(3.0, 0.3, c.size * 1.0), Vector3(s * (c.size * 0.8 - 1.5), 4.0, 2.0), Mats.wood(Color(0.2, 0.1, 0.15)))
		c._box(Vector3(0.05, 1.0, c.size * 1.0), Vector3(s * (c.size * 0.8 - 3.0), 4.6, 2.0), c._mat(c.venue.color, 2.0))
		for k in 25:
			c.far_spots.append(Vector3(s * (c.size * 0.8 - 1.8), 4.15, -c.size * 0.3 + k * c.size * 0.04))
	for k in 6:
		c._cyl(0.25, 0.8, Vector3(lerpf(-c.size * 0.4, c.size * 0.4, k / 5.0), 10.4, c.stage_z + 7.0 + (k % 2) * 6.0), Mats.metal(Color(0.6, 0.6, 0.65)))
	c._sign("AMNESIA", Vector3(0, 9.0, -c.size * 0.7 + 0.3), c.venue.color, 220)
	_area_front(c)


static func _gashouder(c: Club) -> void:
	var R := 27.5
	c.size = 30.0
	c.stage_z = -R + 5.0
	_floor(c, Mats.concrete(Color(0.18, 0.18, 0.18)))
	c.ceil_h = 14.5
	var brick := Mats.brick(Color(0.32, 0.13, 0.08))
	var segs := 48
	for k in segs:
		var a := TAU * k / segs
		var w := c._box(Vector3(TAU * R / segs * 1.05, 14.5, 0.8), Vector3(cos(a) * R, 7.25, sin(a) * R), brick)
		w.rotation.y = -a + PI / 2
	# toit : fermes radiales + 40 panneaux concaves en fleur
	var steel := Mats.metal(Color(0.3, 0.3, 0.32))
	for k in 40:
		var a := TAU * k / 40
		var truss := c._box(Vector3(R, 0.35, 0.25), Vector3(cos(a) * R * 0.5, 16.0, sin(a) * R * 0.5), steel)
		truss.rotation.y = -a
		truss.rotation.z = -0.12
		var panel := c._box(Vector3(R * 0.9, 0.08, TAU * R / 40 * 0.9), Vector3(cos(a + PI / 40) * R * 0.5, 16.3, sin(a + PI / 40) * R * 0.5), c._mat(Color(0.12, 0.12, 0.13), 0.0, 0.6, 0.4))
		panel.rotation.y = -(a + PI / 40)
		panel.rotation.z = -0.15
	c._cyl(1.5, 1.0, Vector3(0, 17.5, 0), steel)
	c.crowd_area = Rect2(-R * 0.65, c.stage_z + 3.5, R * 1.3, R * 1.4)
	for k in 220:
		var a := c.rng.randf() * TAU
		var r := c.rng.randf_range(R * 0.55, R * 0.92)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if p.z > c.stage_z + 4.0:
			c.far_spots.append(p)


static func _printworks(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.16, 0.16, 0.17)))
	c._walls(16.0, Mats.concrete(Color(0.22, 0.22, 0.23)))
	var steel := Mats.metal(Color(0.25, 0.25, 0.27))
	# passerelles des Press Halls
	for lvl in 2:
		var y := 5.0 + lvl * 4.5
		for s in [-1, 1]:
			c._box(Vector3(2.5, 0.25, c.size * 1.3), Vector3(s * (c.size * 0.8 - 1.25), y, 0), steel)
			c._box(Vector3(0.05, 1.0, c.size * 1.3), Vector3(s * (c.size * 0.8 - 2.5), y + 0.6, 0), steel)
			for k in 22:
				c.far_spots.append(Vector3(s * (c.size * 0.8 - 1.3), y + 0.12, -c.size * 0.45 + k * c.size * 0.045))
	# restes des rotatives
	for s in [-1, 1]:
		for k in 3:
			var roll := c._cyl(1.2, 4.0, Vector3(s * c.size * 0.55, 1.2, -c.size * 0.4 + k * 3.0), Mats.metal(Color(0.15, 0.15, 0.16)))
			roll.rotation.z = PI / 2
	# la rampe de lumiere geante qui monte et descend
	var rig := Node3D.new()
	rig.position = Vector3(0, 11.0, c.stage_z + c.size * 0.45)
	c.add_child(rig)
	for x in 7:
		for z in 5:
			var bar := c._box(Vector3(4.0, 0.2, 0.2), Vector3(-12 + x * 4.0, 0, -8 + z * 4.0), c._mat(Color(1, 0.95, 0.85), 3.0), rig)
			bar.rotation.y = 0.0 if (x + z) % 2 == 0 else PI / 2
	c.movers.append(func(delta: float, e: float, pulse: float):
		var target := 11.0 - e * 5.0
		rig.position.y = lerpf(rig.position.y, target, delta * 0.6)
		rig.rotation.y += delta * 0.05 * e)
	_area_front(c, 0.6)


static func _ziggo(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.02, 0.02, 0.02), true))
	c._walls(24.0, c._mat(Color(0.02, 0.02, 0.025), 0.0, 0.0, 0.9))
	_bowl(c, c.size * 0.62, c.size * 0.5, 9, 0.9, 1.3, true, Color(0.04, 0.04, 0.05), 46)
	_bowl_ring_two(c)
	for k in 4:
		var x := -c.size * 0.45 + k * c.size * 0.3
		for j in 3:
			c._box(Vector3(1.2, 1.0, 1.0), Vector3(x, 15.0 - j * 1.05, c.stage_z + 3.0), c._mat(Color(0.03, 0.03, 0.03)))
	c._led(Vector3(-c.stage_w * 0.5 - 6.0, 9.0, c.stage_z + 1.0), Vector2(9, 6))
	c._led(Vector3(c.stage_w * 0.5 + 6.0, 9.0, c.stage_z + 1.0), Vector2(9, 6))
	_area_front(c, 0.5, c.size * 0.5)


static func _bowl_ring_two(c: Club) -> void:
	var mat := c._mat(Color(0.05, 0.05, 0.06))
	var segs := 36
	for k in segs:
		var a := TAU * k / segs
		if sin(a) < -0.55:
			continue
		var p := Vector3(cos(a) * c.size * 0.85, 12.0, sin(a) * c.size * 0.7)
		var seg := c._box(Vector3(TAU * c.size * 0.85 / segs * 1.05, 1.0, 3.0), p, mat)
		seg.rotation.y = -a + PI / 2
		c.far_spots.append(p + Vector3(0, 0.5, 0))
		c.far_spots.append(p + Vector3(cos(a) * 0.8, 0.5, sin(a) * 0.8))


# ---------------------------------------------------------------- festivals

static func _hartplaza(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.45, 0.44, 0.42)))
	c.ceil_h = 100.0
	# riviere de Detroit derriere la scene
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.03, 0.08, 0.12)
	water.metallic = 0.6
	water.roughness = 0.05
	c._box(Vector3(c.size * 6, 0.1, c.size * 2), Vector3(0, -0.3, c.stage_z - c.size * 1.4), water)
	# fontaine Dodge : anneau d'acier sur deux pieds
	var steel := Mats.metal(Color(0.75, 0.75, 0.78))
	var fx := c.size * 0.55
	var fz := c.stage_z + c.size * 0.2
	var ring := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 6.0
	tor.outer_radius = 6.8
	ring.mesh = tor
	ring.material_override = steel
	ring.position = Vector3(fx, 9.0, fz)
	ring.rotation.z = 0.2
	c.add_child(ring)
	for s in [-1, 1]:
		var leg := c._cyl(0.5, 10.0, Vector3(fx + s * 3.0, 4.5, fz), steel)
		leg.rotation.z = -s * 0.35
	c._cyl(9.0, 0.5, Vector3(fx, 0.25, fz), Mats.concrete())
	# Renaissance Center + skyline
	var rc := Vector3(-c.size * 0.4, 0, c.stage_z - c.size * 1.8)
	c._cyl(6.0, 75.0, rc + Vector3(0, 37.5, 0), c._mat(Color(0.12, 0.14, 0.18), 0.0, 0.9, 0.15))
	for k in 4:
		var a := k * PI / 2 + PI / 4
		c._cyl(4.0, 48.0, rc + Vector3(cos(a) * 11, 24, sin(a) * 11), c._mat(Color(0.12, 0.14, 0.18), 0.0, 0.9, 0.15))
	c._cyl(6.3, 1.0, rc + Vector3(0, 74, 0), c._mat(Color(0.3, 0.6, 1.0), 3.0))
	_skyline(c, 25, c.size * 2.0, 45)
	_area_front(c, 0.6)


static func _dour(c: Club) -> void:
	_floor(c, Mats.grass())
	c.ceil_h = 100.0
	# terril (crassier) en fond
	c._cyl(6.0, 45.0, Vector3(c.size * 0.3, 22.5, c.stage_z - c.size * 2.0), c._mat(Color(0.12, 0.11, 0.1)), c, 70.0)
	# la Machine a Feu : batiment minier en brique + cheminee
	var brick := Mats.brick(Color(0.35, 0.14, 0.08))
	c._box(Vector3(18, 12, 10), Vector3(-c.size * 0.8, 6, c.stage_z - 5), brick)
	c._cyl(1.6, 30.0, Vector3(-c.size * 0.8 + 6, 15, c.stage_z - 8), brick, c, 2.2)
	# grande scene couverte
	var tm := Mats.metal(Color(0.5, 0.5, 0.55))
	for x in [-c.stage_w * 0.5 - 1.5, c.stage_w * 0.5 + 1.5]:
		c._box(Vector3(0.6, 14, 0.6), Vector3(x, 7, c.stage_z - 1.0), tm)
	c._box(Vector3(c.stage_w + 6, 1.0, 9), Vector3(0, 14, c.stage_z - 1.0), c._mat(Color(0.05, 0.05, 0.05)))
	c._sign("DOUR", Vector3(0, 15.5, c.stage_z + 3.6), c.venue.color, 300)
	for k in 12:
		var fl := c._box(Vector3(0.05, 1.6, 1.0), Vector3(-c.size * 0.7 + k * c.size * 0.12, 7.0, c.size * 0.6), c._mat(Color.from_hsv(k / 12.0, 0.8, 0.9), 0.6))
		c._box(Vector3(0.06, 7.0, 0.06), Vector3(0, -3.0, -0.5), tm, fl)
	c._decor_fire(Vector3(c.size * 0.6, 0.3, c.size * 0.4), 1.4)
	_area_front(c, 0.65)


static func _awakenings(c: Club) -> void:
	_floor(c, Mats.grass())
	c.ceil_h = 100.0
	# lac
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.03, 0.07, 0.1)
	water.metallic = 0.7
	water.roughness = 0.03
	c._box(Vector3(c.size * 2, 0.1, c.size * 1.2), Vector3(-c.size * 1.6, -0.25, 0), water)
	_trees(c, 70, c.size * 1.0, c.size * 1.5, PI * 1.6, -PI * 0.3)
	# structure de scene massive (Area V)
	var tm := Mats.metal(Color(0.45, 0.45, 0.5))
	for k in 6:
		var x := lerpf(-c.stage_w * 0.5 - 6, c.stage_w * 0.5 + 6, k / 5.0)
		c._box(Vector3(0.5, 18, 0.5), Vector3(x, 9, c.stage_z - 2.0), tm)
	c._box(Vector3(c.stage_w + 14, 0.6, 0.6), Vector3(0, 18, c.stage_z - 2.0), tm)
	c._box(Vector3(c.stage_w + 14, 0.6, 0.6), Vector3(0, 12, c.stage_z - 2.0), tm)
	c._led(Vector3(0, 13.5, c.stage_z - 2.4), Vector2(c.stage_w + 10, 7))
	c._led(Vector3(-c.stage_w * 0.5 - 7.5, 7.0, c.stage_z + 0.5), Vector2(5, 8))
	c._led(Vector3(c.stage_w * 0.5 + 7.5, 7.0, c.stage_z + 0.5), Vector2(5, 8))
	c._sign("AWAKENINGS", Vector3(0, 19.5, c.stage_z - 1.5), c.venue.color, 320)
	_area_front(c, 0.65)


static func _monegros(c: Club) -> void:
	_floor(c, Mats.sand())
	c.ceil_h = 100.0
	c.fog_base += 0.015
	# mesas rocheuses au loin
	for k in 10:
		var a := c.rng.randf_range(PI * 1.05, PI * 1.95)
		var r := c.size * c.rng.randf_range(2.0, 3.2)
		var h := c.rng.randf_range(10, 25)
		c._cyl(c.rng.randf_range(12, 30), h, Vector3(cos(a) * r, h / 2 - 1, sin(a) * r), c._mat(Color(0.45, 0.32, 0.2), 0.0, 0.0, 1.0), c, c.rng.randf_range(30, 45))
	# grande scene du desert (80 m de long, 20 m de haut, a l'echelle du jeu)
	var tm := Mats.metal(Color(0.35, 0.33, 0.3))
	var L := c.size * 1.1
	for k in 9:
		var x := lerpf(-L * 0.5, L * 0.5, k / 8.0)
		c._box(Vector3(0.7, 20, 0.7), Vector3(x, 10, c.stage_z - 2.5), tm)
	for y in [7.0, 14.0, 20.0]:
		c._box(Vector3(L, 0.6, 0.6), Vector3(0, y, c.stage_z - 2.5), tm)
	c._led(Vector3(0, 12.0, c.stage_z - 2.9), Vector2(c.stage_w + 8, 9))
	# poussiere en suspension
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(c.size, 2.0, c.size)
	m.direction = Vector3(1, 0.2, 0)
	m.spread = 30.0
	m.initial_velocity_min = 0.5
	m.initial_velocity_max = 1.5
	m.gravity = Vector3(0, 0.02, 0)
	m.scale_min = 2.0
	m.scale_max = 5.0
	m.color_ramp = c._ramp([Color(0.8, 0.6, 0.4, 0.0), Color(0.8, 0.6, 0.4, 0.12), Color(0.8, 0.6, 0.4, 0.0)])
	var dust := c._particles(Vector3(0, 2.0, 0), 160, 10.0, m, 4.0, Color(0.8, 0.65, 0.45, 0.25), false)
	dust.one_shot = false
	dust.explosiveness = 0.0
	dust.preprocess = 10.0
	dust.emitting = true
	_area_front(c, 0.65)


static func _gelredome(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.04, 0.04, 0.05), true))
	_bowl(c, c.size * 0.55, c.size * 0.45, 12, 1.0, 1.4, true, Color(0.08, 0.08, 0.1), 60)
	_roof(c, 30.0)
	# grappes d'enceintes suspendues
	var black := c._mat(Color(0.03, 0.03, 0.03))
	for k in 10:
		var a := TAU * k / 10
		var p := Vector3(cos(a) * c.size * 0.3, 22.0, sin(a) * c.size * 0.25 + c.size * 0.1)
		for j in 6:
			c._box(Vector3(1.4, 0.6, 1.0), p - Vector3(0, j * 0.62, 0), black)
	# scene a theme geante
	var tm := Mats.metal(Color(0.2, 0.2, 0.22))
	c._box(Vector3(c.stage_w + 30, 26, 2), Vector3(0, 13, c.stage_z - 5.0), c._mat(Color(0.03, 0.03, 0.04)))
	var arch := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 11.0
	tor.outer_radius = 12.5
	arch.mesh = tor
	arch.material_override = c._mat(c.venue.color, 3.0)
	arch.rotation.x = PI / 2
	arch.position = Vector3(0, 6.0, c.stage_z - 3.5)
	c.add_child(arch)
	c._led(Vector3(0, 10.0, c.stage_z - 3.9), Vector2(16, 9))
	for s in [-1, 1]:
		c._led(Vector3(s * (c.stage_w * 0.5 + 10), 11.0, c.stage_z - 3.8), Vector2(8, 14))
		c._box(Vector3(0.8, 24, 0.8), Vector3(s * (c.stage_w * 0.5 + 4.5), 12, c.stage_z - 3.0), tm)
	_area_front(c, 0.5, c.size * 0.45)


static func _arena(c: Club) -> void:
	_floor(c, Mats.club_floor(Color(0.03, 0.03, 0.04), true))
	_bowl(c, c.size * 0.62, c.size * 0.55, 14, 1.1, 1.5, false, Color(0.12, 0.12, 0.14), 70)
	_roof(c, 34.0, Color(0.06, 0.06, 0.07))
	c.crowd_area = Rect2(-c.size * 0.55, -c.size * 0.55, c.size * 1.1, c.size * 1.1)


## Scene 360 au centre : plateforme ronde, cage, anneaux cinetiques, cube LED.
static func center_stage(c: Club) -> void:
	var steel := Mats.metal(Color(0.4, 0.4, 0.45))
	c._cyl(4.5, 1.2, Vector3(0, 0.6, 0), Mats.metal(Color(0.1, 0.1, 0.11)))
	var edge := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 4.45
	tor.outer_radius = 4.6
	edge.mesh = tor
	edge.material_override = c._mat(c.venue.color, 4.0)
	edge.position.y = 1.2
	c.add_child(edge)
	# cage
	for k in 24:
		var a := TAU * k / 24
		c._box(Vector3(0.06, 5.0, 0.06), Vector3(cos(a) * 3.2, 3.7, sin(a) * 3.2), steel)
	for y in [1.25, 6.2]:
		var r := MeshInstance3D.new()
		var t2 := TorusMesh.new()
		t2.inner_radius = 3.15
		t2.outer_radius = 3.3
		r.mesh = t2
		r.material_override = steel
		r.position.y = y
		c.add_child(r)
	# anneaux cinetiques
	var rings := []
	for k in 4:
		var rg := MeshInstance3D.new()
		var t3 := TorusMesh.new()
		t3.inner_radius = 5.0 + k * 2.0
		t3.outer_radius = 5.25 + k * 2.0
		rg.mesh = t3
		rg.material_override = c._mat(Color(1, 1, 1), 3.0)
		rg.position.y = 10.0 + k * 2.0
		c.add_child(rg)
		rings.append(rg)
	c.movers.append(func(delta: float, e: float, pulse: float):
		for k in rings.size():
			var rg: MeshInstance3D = rings[k]
			var target: float = 7.5 + k * 1.8 + (1.0 - e) * 6.0 + sin(c.t * 0.7 + k) * 1.2
			rg.position.y = lerpf(rg.position.y, target, delta * 0.8)
			rg.rotation.x = sin(c.t * 0.4 + k) * 0.25 * e
			rg.rotation.z = cos(c.t * 0.5 + k) * 0.25 * e
			(rg.material_override as StandardMaterial3D).emission = c.palette[k % 2]
			(rg.material_override as StandardMaterial3D).albedo_color = c.palette[k % 2])
	# cube LED suspendu
	for k in 4:
		var a := k * PI / 2
		var lm := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(10, 6)
		lm.mesh = qm
		var sm := ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = Club.LED_SHADER
		sm.shader = sh
		lm.material_override = sm
		lm.position = Vector3(sin(a) * 5.0, 22.0, cos(a) * 5.0)
		lm.rotation.y = a
		c.add_child(lm)
		c.led_mats.append(sm)
	# enceintes suspendues autour
	for k in 8:
		var a := TAU * k / 8
		for j in 4:
			c._box(Vector3(1.2, 0.6, 1.0), Vector3(cos(a) * 9.0, 16.0 - j * 0.62, sin(a) * 9.0), c._mat(Color(0.03, 0.03, 0.03)))


# ---------------------------------------------------------------- details

static func _poster(c: Club, pos: Vector3, rot_y: float, idx: int) -> void:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.4)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/posters/poster%d.png" % (idx % 6))
	m.roughness = 0.9
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = 0.15
	mi.material_override = m
	mi.position = pos
	mi.rotation.y = rot_y
	c.add_child(mi)


static func _bar(c: Club, x: float, z0: float, length: float) -> void:
	var side := signf(x)
	c._box(Vector3(0.9, 1.1, length), Vector3(x, 0.55, z0), Mats.wood(Color(0.12, 0.07, 0.05)))
	c._box(Vector3(0.95, 0.05, length + 0.05), Vector3(x, 1.12, z0), Mats.metal(Color(0.6, 0.6, 0.62)))
	c._box(Vector3(0.05, 0.05, length), Vector3(x - side * 0.48, 1.0, z0), c._mat(c.venue.color, 3.0))
	var sx := x + side * 1.6
	for lvl in 2:
		c._box(Vector3(0.35, 0.04, length), Vector3(sx, 1.5 + lvl * 0.5, z0), c._mat(Color(0.9, 0.9, 1.0), 0.4, 0.0, 0.2))
	var mm := MultiMesh.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.03
	bm.bottom_radius = 0.045
	bm.height = 0.3
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.emission_enabled = true
	mat.emission_energy_multiplier = 0.6
	mat.roughness = 0.1
	bm.material = mat
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = bm
	var n := int(length / 0.12) * 2
	mm.instance_count = n
	for k in n:
		var lvl := k % 2
		mm.set_instance_transform(k, Transform3D(Basis(), Vector3(sx, 1.67 + lvl * 0.5, z0 - length * 0.5 + (k / 2) * 0.12 + 0.06)))
		mm.set_instance_color(k, Color.from_hsv(c.rng.randf(), 0.6, c.rng.randf_range(0.4, 1.0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	c.add_child(mi)
	var gl := OmniLight3D.new()
	gl.light_color = c.venue.color
	gl.light_energy = 0.8
	gl.omni_range = 4.0
	gl.position = Vector3(sx, 2.0, z0)
	c.add_child(gl)


static func props(c: Club, id: String) -> void:
	var club_ids := ["rex", "crossclub", "tresor", "fabric", "razzmatazz", "womb", "amnesia", "berghain"]
	# affiches dans les clubs
	if id in club_ids and id != "berghain":
		for k in 6:
			var side := -1.0 if k % 2 == 0 else 1.0
			_poster(c, Vector3(side * (c.size * 0.8 - 0.22), 1.9, c.stage_z + 6.0 + (k / 2) * 2.2), -side * PI / 2, k + hash(id))
	# bars
	if id in ["crossclub", "fabric", "razzmatazz", "womb", "amnesia", "berghain", "gashouder", "printworks"]:
		var bx := -(c.size * 0.8 - 1.0)
		if id == "gashouder":
			bx = -20.0
		_bar(c, bx, c.stage_z + c.size * 0.55, minf(c.size * 0.4, 10.0))
	# panneaux de sortie
	if not c.outdoor:
		for side in [-1, 1]:
			var ex := c._box(Vector3(0.6, 0.22, 0.05), Vector3(side * c.size * 0.5, minf(c.ceil_h - 0.6, 3.0), c.size * 0.7 - 0.25), c._mat(Color(0.1, 1, 0.3), 3.0))
			ex.name = "exit"
	# barrieres anti-foule devant la scene
	if c.size >= 20.0 and not c.center:
		var barrier := Mats.metal(Color(0.55, 0.55, 0.58))
		var w := c.stage_w * 0.5 + 3.0
		c._box(Vector3(w * 2.0, 1.1, 0.08), Vector3(0, 0.55, c.stage_z + 2.9), barrier)
		c._box(Vector3(w * 2.0, 0.08, 0.6), Vector3(0, 0.04, c.stage_z + 3.15), barrier)
		var x := -w
		while x <= w:
			c._box(Vector3(0.06, 1.15, 0.06), Vector3(x, 0.57, c.stage_z + 2.9), barrier)
			x += 1.2
	elif c.center:
		for k in 36:
			var a := TAU * k / 36
			var b := c._box(Vector3(0.9, 1.1, 0.06), Vector3(cos(a) * 5.2, 0.55, sin(a) * 5.2), Mats.metal(Color(0.55, 0.55, 0.58)))
			b.rotation.y = -a + PI / 2
	# regie (FOH) au milieu du public des grands evenements
	if c.venue.far >= 1200 and not c.center:
		var fz := c.stage_z + c.size * 0.5
		c._box(Vector3(5, 0.5, 3.5), Vector3(0, 0.25, fz), Mats.metal(Color(0.15, 0.15, 0.16)))
		c._box(Vector3(3.2, 0.9, 0.8), Vector3(0, 0.95, fz - 0.6), c._mat(Color(0.05, 0.05, 0.06), 0.0, 0.5, 0.4))
		for k in 10:
			c._box(Vector3(0.18, 0.02, 0.12), Vector3(-1.4 + k * 0.3, 1.41, fz - 0.6), c._mat(Color.from_hsv(k / 10.0, 0.7, 1), 3.0))
		if c.outdoor:
			for xx in [-2.4, 2.4]:
				for zz in [-1.6, 1.6]:
					c._box(Vector3(0.12, 3.5, 0.12), Vector3(xx, 1.75, fz + zz), Mats.metal())
			c._box(Vector3(5.2, 0.15, 3.6), Vector3(0, 3.5, fz), c._mat(Color(0.05, 0.05, 0.05)))
		for k in 4:
			var cable := c._box(Vector3(0.12, 0.05, fz - c.stage_z - 4.0), Vector3(-0.6 + k * 0.4, 0.03, (fz + c.stage_z + 3.0) * 0.5), c._mat(Color(0.02, 0.02, 0.02)))
			cable.name = "cable"
	# affiche geante du festival
	if c.venue.has("event_day") and not c.demo:
		if c.outdoor:
			FestPoster.billboard(c, c.venue, Vector3(-c.size * 0.45, 5.5, c.stage_z + c.size * 0.35), PI * 0.3, 7.0)
		elif not c.center:
			FestPoster.billboard(c, c.venue, Vector3(-(c.size * 0.8 - 0.35), 4.0, c.stage_z + c.size * 0.3), PI / 2, 5.0)
	# tours de delai / eclairage dans les festivals
	if c.outdoor and c.venue.far >= 2500:
		for side in [-1, 1]:
			var tz := c.stage_z + c.size * 0.7
			var tx: float = side * c.size * 0.35
			c._box(Vector3(0.4, 10, 0.4), Vector3(tx, 5, tz), Mats.metal())
			for j in 3:
				c._box(Vector3(1.0, 0.9, 0.9), Vector3(tx, 8.5 - j * 0.95, tz - 0.6), c._mat(Color(0.03, 0.03, 0.03)))


# ---------------------------------------------------------------- v9 : nouvelles salles

## Fuse (Bruxelles) : club en brique, plafond bas, neons rouges, mezzanine
static func _fuse(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.1, 0.1, 0.1)))
	c._walls(4.6, Mats.brick(Color(0.28, 0.12, 0.09)))
	c.fog_base += 0.02
	for k in 7:
		c._box(Vector3(c.size * 1.2, 0.06, 0.06), Vector3(0, 4.3, -c.size * 0.45 + k * c.size * 0.17), c._mat(Color(1, 0.08, 0.1), 6.0))
	# mezzanine au fond
	var steel := Mats.metal(Color(0.2, 0.2, 0.22))
	var mz := c.size * 0.55
	c._box(Vector3(c.size * 1.4, 0.25, 3.0), Vector3(0, 2.6, mz), steel)
	c._box(Vector3(c.size * 1.4, 0.9, 0.05), Vector3(0, 3.15, mz - 1.5), Mats.metal(Color(0.4, 0.4, 0.42)))
	for k in 8:
		c._box(Vector3(0.15, 2.6, 0.15), Vector3(-c.size * 0.65 + k * c.size * 0.185, 1.3, mz - 1.4), steel)
	for k in 10:
		c.far_spots.append(Vector3(-c.size * 0.6 + k * c.size * 0.13, 2.73, mz - 0.4))
	_area_front(c, 0.5)


## Bassiani (Tbilissi) : ancienne piscine olympique sous le stade Dinamo Arena
static func _bassiani(c: Club) -> void:
	var tiles := _shader_mat(TILES)
	var dark := _shader_mat(TILES)
	dark.set_shader_parameter("col", Color(0.12, 0.16, 0.2))
	_floor(c, dark)
	c._walls(7.5, tiles)
	c.fog_base += 0.03
	# bords du bassin : le dancefloor est au fond de la piscine
	var lip := 1.6
	for s in [-1.0, 1.0]:
		c._box(Vector3(2.2, lip, c.size * 1.3), Vector3(s * (c.size * 0.8 - 1.3), lip * 0.5, 0), tiles)
		# echelles
		for z in [-0.2, 0.25]:
			var x: float = s * (c.size * 0.8 - 2.45)
			for k in 2:
				c._cyl(0.035, 2.0, Vector3(x, 1.0, c.size * z + k * 0.5 - 0.25), Mats.metal(Color(0.7, 0.7, 0.72)))
	c._box(Vector3(c.size * 1.6, lip, 2.5), Vector3(0, lip * 0.5, c.size * 0.7 - 1.45), tiles)
	# plots de depart numerotes
	for k in 8:
		var x := -c.size * 0.6 + k * c.size * 0.17
		c._box(Vector3(0.6, 0.5, 0.7), Vector3(x, lip + 0.25, c.size * 0.7 - 2.3), c._mat(Color(0.85, 0.85, 0.88), 0.0, 0.1, 0.4))
		c._sign(str(k + 1), Vector3(x, lip + 0.3, c.size * 0.7 - 2.66), Color(0.1, 0.2, 0.4), 60).rotation.y = PI
	# lignes de couloir au sol
	for k in 7:
		c._box(Vector3(0.25, 0.01, c.size * 1.1), Vector3(-c.size * 0.5 + k * c.size * 0.165, 0.02, 0.0), c._mat(Color(0.05, 0.1, 0.25)))
	# neons blancs froids
	for k in 5:
		c._box(Vector3(c.size * 1.1, 0.06, 0.06), Vector3(0, 7.2, -c.size * 0.4 + k * c.size * 0.22), c._mat(Color(0.8, 0.9, 1.0), 4.0))
	for k in 12:
		c.far_spots.append(Vector3(-c.size * 0.55 + k * c.size * 0.1, lip, c.size * 0.7 - 1.6))
	_area_front(c, 0.48, c.size * 0.62)


## D-Edge (Sao Paulo) : murs et plafond entierement en LED
static func _dedge(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.06, 0.06, 0.07)))
	c._walls(4.8, c._mat(Color(0.02, 0.02, 0.02)))
	var n0 := c.get_child_count()
	for s in [-1.0, 1.0]:
		c._led(Vector3(s * (c.size * 0.8 - 0.3), 2.4, c.size * 0.05), Vector2(c.size * 1.1, 4.2))
		for k in range(n0, c.get_child_count()):
			var ch := c.get_child(k) as Node3D
			if ch:
				ch.rotation.y = -s * PI / 2
		n0 = c.get_child_count()
	c._led(Vector3(0, 4.55, c.size * 0.05), Vector2(c.size * 1.4, c.size * 1.1))
	for k in range(n0, c.get_child_count()):
		var ch2 := c.get_child(k) as Node3D
		if ch2:
			ch2.rotation.x = PI / 2
	_area_front(c, 0.5)


## Patrick Miller (Mexico) : immense entrepot, peinture fluo, cabine surelevee
static func _patrick(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.22, 0.22, 0.23)))
	c._walls(10.0, Mats.metal(Color(0.12, 0.12, 0.14)), false)
	_roof(c, 10.0)
	var steel := Mats.metal(Color(0.3, 0.3, 0.32))
	for k in 6:
		var z := -c.size * 0.55 + k * c.size * 0.24
		c._box(Vector3(c.size * 1.6, 0.4, 0.3), Vector3(0, 9.4, z), steel)
	# formes fluo peintes sur les murs (lumiere noire)
	var cols := [Color(1, 0.1, 0.8), Color(0.3, 1, 0.2), Color(1, 0.9, 0.1), Color(0.1, 0.8, 1)]
	for k in 26:
		var s := -1.0 if k % 2 == 0 else 1.0
		var b := c._box(Vector3(0.03, c.rng.randf_range(0.15, 0.4), c.rng.randf_range(1.5, 5.0)), Vector3(s * (c.size * 0.8 - 0.22), c.rng.randf_range(1.0, 8.0), c.rng.randf_range(-c.size * 0.5, c.size * 0.6)), c._mat(cols[k % 4], 3.5))
		b.rotation.x = c.rng.randf_range(-0.8, 0.8)
	# echafaudage autour de la cabine
	for x in [-c.stage_w * 0.55, c.stage_w * 0.55]:
		for z in [c.stage_z - 2.0, c.stage_z + 1.5]:
			c._box(Vector3(0.1, 6.0, 0.1), Vector3(x, 3.0, z), steel)
	c._box(Vector3(c.stage_w * 1.15, 0.15, 3.7), Vector3(0, 6.0, c.stage_z - 0.25), steel)
	_area_front(c, 0.6)


## Nuits Sonores (Lyon) : La Sucriere, ancien entrepot de sucre au bord de la Saone
static func _sucriere(c: Club) -> void:
	_floor(c, Mats.concrete(Color(0.2, 0.2, 0.2)))
	c._walls(11.0, Mats.concrete(Color(0.35, 0.33, 0.3)))
	var pil := Mats.concrete(Color(0.4, 0.38, 0.35))
	for row in 3:
		for k in 6:
			var x := -c.size * 0.65 + k * c.size * 0.26
			var z := -c.size * 0.1 + row * c.size * 0.28
			if absf(x) < c.stage_w * 0.6 and z < c.stage_z + 6.0:
				continue
			c._box(Vector3(0.8, 11.0, 0.8), Vector3(x, 5.5, z), pil)
	# grandes verrieres sur la Saone (nuit bleue)
	for s in [-1.0, 1.0]:
		for k in 6:
			c._box(Vector3(0.05, 3.5, 3.2), Vector3(s * (c.size * 0.8 - 0.22), 7.5, -c.size * 0.45 + k * c.size * 0.22), c._mat(Color(0.12, 0.2, 0.4), 1.2))
	# grandes fresques (affiches geantes)
	for k in 4:
		_poster(c, Vector3(-c.size * 0.8 + 0.25, 4.0, -c.size * 0.3 + k * c.size * 0.28), PI / 2, k + 3)
	_area_front(c, 0.6)
