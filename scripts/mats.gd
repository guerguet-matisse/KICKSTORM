class_name Mats
extends RefCounted
## Materiaux proceduraux (beton, briques, metal, sol de club, herbe, bois) avec cache.

static var _cache := {}


static func _noise(seed: int, freq: float, normal := false, w := 512, h := 512, octaves := 4) -> NoiseTexture2D:
	var key := "n%d_%f_%s_%d_%d" % [seed, freq, normal, w, h]
	if _cache.has(key):
		return _cache[key]
	var n := FastNoiseLite.new()
	n.seed = seed
	n.frequency = freq
	n.fractal_octaves = octaves
	var tx := NoiseTexture2D.new()
	tx.width = w
	tx.height = h
	tx.seamless = true
	tx.noise = n
	if normal:
		tx.as_normal_map = true
		tx.bump_strength = 6.0
	_cache[key] = tx
	return tx


static func _base(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	return m


static func _tex(name: String) -> Texture2D:
	var key := "t_" + name
	if not _cache.has(key):
		_cache[key] = load("res://assets/tex/%s.png" % name)
	return _cache[key]


static func _pbr(name: String, col: Color, scale: float, metal := 0.0, normal_scale := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.albedo_texture = _tex(name + "_albedo")
	m.normal_enabled = true
	m.normal_texture = _tex(name + "_normal")
	m.normal_scale = normal_scale
	m.roughness_texture = _tex(name + "_rough")
	m.roughness = 1.0
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


## La couleur sert de teinte (blanc = texture d'origine)
static func concrete(col := Color(0.32, 0.32, 0.33)) -> StandardMaterial3D:
	return _pbr("concrete", (col * 1.9).clamp(), 0.12)


static func metal(col := Color(0.5, 0.5, 0.55)) -> StandardMaterial3D:
	return _pbr("metal", (col * 1.8).clamp(), 0.25, 0.85, 0.6)


static func grass() -> StandardMaterial3D:
	return _pbr("grass", Color.WHITE, 0.06)


static func sand() -> StandardMaterial3D:
	return _pbr("sand", Color.WHITE, 0.05)


static func wood(col := Color(0.35, 0.2, 0.1)) -> StandardMaterial3D:
	return _pbr("wood", (col * 2.6).clamp(), 0.3)


static func brick(col := Color(0.35, 0.12, 0.08)) -> StandardMaterial3D:
	return _pbr("brick", (col * 2.4).clamp(), 0.25, 0.0, 1.4)


static func club_floor(col := Color(0.05, 0.05, 0.06), glossy := true) -> StandardMaterial3D:
	var m := _pbr("floor", (col * 9.0).clamp(), 0.15, 0.2)
	if not glossy:
		m.roughness_texture = null
		m.roughness = 0.8
	return m


const BRICK := """
shader_type spatial;
uniform vec3 brick : source_color = vec3(0.35, 0.12, 0.08);
uniform vec3 mortar : source_color = vec3(0.12, 0.11, 0.1);
uniform float scale = 4.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = vec2(wp.x + wp.z, wp.y) * scale * vec2(1.0, 2.0);
	float row = floor(uv.y);
	uv.x += mod(row, 2.0) * 0.5;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);
	float m = step(0.06, f.x) * step(0.1, f.y);
	vec3 b = brick * (0.75 + 0.5 * h(cell));
	ALBEDO = mix(mortar, b, m);
	ROUGHNESS = 0.9;
	NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), vec3(0.5 + (f.x - 0.5) * 0.15, 0.5 + (f.y - 0.5) * 0.15, 1.0), m);
}
"""

const CLUB_FLOOR := """
shader_type spatial;
uniform vec3 tile : source_color = vec3(0.05, 0.05, 0.06);
uniform vec3 line : source_color = vec3(0.02, 0.02, 0.02);
uniform float reflect_amt = 0.15;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = wp.xz * 0.8;
	vec2 c = floor(uv);
	vec2 f = fract(uv);
	float m = step(0.03, f.x) * step(0.03, f.y);
	float dirt = h(floor(wp.xz * 6.0)) * 0.3;
	ALBEDO = mix(line, tile * (0.85 + 0.3 * h(c)), m);
	ROUGHNESS = mix(0.9, reflect_amt + dirt, m);
	METALLIC = 0.2;
}
"""


static func soft_tex() -> GradientTexture2D:
	if _cache.has("soft"):
		return _cache["soft"]
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.add_point(0.4, Color(1, 1, 1, 0.5))
	g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.0, 0.5)
	tx.width = 64
	tx.height = 64
	_cache["soft"] = tx
	return tx


const BEAM := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 col : source_color = vec3(1.0);
uniform float intensity = 1.0;
varying float vy;
varying vec3 axis;
void vertex() { vy = UV.y; axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0);
	float fade = (1.0 - vy) * (1.0 - vy);
	float near = smoothstep(1.0, 6.0, length(VERTEX));
	ALBEDO = col * intensity;
	float along = abs(dot(axis, VIEW));
	ALPHA = clamp((1.0 - edge) * fade * near * 0.07 * intensity * (1.0 - smoothstep(0.55, 0.95, along)), 0.0, 1.0);
}
"""


static func beam() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var s: Shader
	if _cache.has("beam_shader"):
		s = _cache["beam_shader"]
	else:
		s = Shader.new()
		s.code = BEAM
		_cache["beam_shader"] = s
	m.shader = s
	return m
