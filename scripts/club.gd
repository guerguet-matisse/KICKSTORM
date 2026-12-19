class_name Club
extends Node3D
## Club 3D : decor texture par salle, booth, DJ humanoide, jeu de lumiere avec faisceaux,
## lasers (eventail / nappe / tunnel), brouillard, CO2, feu, etincelles, feux d'artifice,
## post-traitement, foule, 5 cameras.

const CAM_NAMES := ["1re personne", "3e personne", "Dans la foule", "Vue aérienne", "Caméra libre (clic droit + molette)", "Réalisateur (auto)"]
const SCENES := ["sweep", "chase", "fan", "random", "ballyhoo", "strobe"]
const LASER_MODES := ["fan", "sheet", "tunnel"]
const PALETTES := [
	[Color(1, 0.1, 0.2), Color(1, 1, 1)],
	[Color(0.1, 0.4, 1), Color(0.9, 0.1, 1)],
	[Color(0.1, 1, 0.3), Color(1, 1, 0.1)],
	[Color(1, 0.4, 0), Color(1, 0, 0.1)],
	[Color(0, 1, 1), Color(0.2, 0.2, 1)],
	[Color(1, 1, 1), Color(1, 0.2, 0.6)],
]

var venue: Dictionary
var size := 20.0
var stage_z := 0.0
var outdoor := false
var stage_w := 12.0
var ceil_h := 100.0
var center := false
var far_spots := PackedVector3Array()
var far_depth := 0.0
var crowd_area := Rect2()
var pulse_mats: Array[ShaderMaterial] = []
var movers: Array = []
var ceiling_co2 := false
var q := 2
var demo := false

var cams: Array[Camera3D] = []
var cam_mode := 0
var tp_angle := 0.0
var tp_dist := 14.0
var free_yaw := 0.0
var free_pitch := -0.3
var free_dist := 16.0
var free_target := Vector3.ZERO
var shake := 0.0

var crowd := Crowd.new()
var spots: Array[SpotLight3D] = []
var beams: Array[ShaderMaterial] = []
var spot_targets: Array[Vector2] = []
var spot_cur: Array[Vector2] = []
var lasers: Array[MeshInstance3D] = []
var laser_mode := "fan"
var led_mats: Array[ShaderMaterial] = []
var led_mode := 0
var led_beats := 0
var led_drop := 0.0


func _next_led() -> void:
	led_beats = beat_count
	var prev := led_mode
	while led_mode == prev:
		led_mode = rng.randi() % 8
var wash: OmniLight3D
var env: Environment
var co2: Array[GPUParticles3D] = []
var fx: ShowFX
var pyro: Array[GPUParticles3D] = []
var fireballs: Array[GPUParticles3D] = []
var flame_bar: Array[GPUParticles3D] = []
var sparks: Array[GPUParticles3D] = []
var fireworks: Array[GPUParticles3D] = []
var fw_queue: Array = []
var decor_fires: Array[OmniLight3D] = []
var puffers: Array[GPUParticles3D] = []
var confetti: GPUParticles3D
var spinners: Array[Node3D] = []
var post_mat: ShaderMaterial
var led_logo: Label3D
var laser_name: Label3D

# Booth
var jogs: Array[MeshInstance3D] = []
var play_mats: Array[StandardMaterial3D] = []
var screen_mats: Array[StandardMaterial3D] = []
var ch_faders: Array[MeshInstance3D] = []
var xf_cap: MeshInstance3D
var knobs: Array = [[], []]
var vus: Array[MeshInstance3D] = []

# DJ
var dj_root: Node3D
var dj: DJModel
var guest: DJModel
var power := true
var booth_col := Color(1, 0.2, 0.35)
var hand_target := [Vector3.ZERO, Vector3.ZERO]
var touch_timer := [0.0, 0.0]
var touch_pos := [Vector3.ZERO, Vector3.ZERO]
var anchors := {}

# Jeu de lumiere
var t := 0.0
var scene := "sweep"
var palette: Array = PALETTES[0]
var director_shot := 0
var director_t := 0.0
var director_beats := 0
var beat_count := 0
var last_phase := 0.0
var scene_beats := 0
var flash := 0.0
var storm := 0.0
var strobe_time := 0.0
var flame_time := 0.0
var aberration := 0.0
var fog_base := 0.01
var fog_puff := 0.0
var puff_timer := 12.0
var rng := RandomNumberGenerator.new()

const LED_SHADER := """
shader_type spatial;
render_mode unshaded;
uniform float beat = 0.0;
uniform float energy = 0.5;
uniform float bass = 0.0;
uniform float mode = 0.0;
uniform float drop = 0.0;
uniform vec3 col : source_color = vec3(1.0, 0.2, 0.1);
uniform vec3 col2 : source_color = vec3(1.0);
uniform float tm = 0.0;
uniform float aspect = 2.4;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; } return v; }
float line(float d, float w) { return smoothstep(w, 0.0, abs(d)); }

void fragment() {
	vec2 res = vec2(240.0, 100.0);
	vec2 uv = floor(UV * res) / res;
	vec2 fp = fract(UV * res);
	float pix = smoothstep(0.0, 0.25, fp.x) * smoothstep(1.0, 0.75, fp.x) * smoothstep(0.0, 0.25, fp.y) * smoothstep(1.0, 0.75, fp.y);
	vec2 p = (uv - 0.5) * vec2(aspect, 1.0);
	float kick = pow(1.0 - beat, 3.0);
	float m = 0.0;
	int md = int(mode + 0.5);
	if (md == 0) {
		// lignes de balayage horizontales, une par temps
		float y = fract(uv.y * 6.0 + tm * 0.6);
		m = line(y - 0.5, 0.06 + 0.12 * kick) * (0.4 + 0.6 * kick);
	} else if (md == 1) {
		// tunnel de rectangles qui avancent
		float r = max(abs(p.x) / aspect * 2.0, abs(p.y) * 2.0);
		m = line(fract(log(r + 0.001) * 1.6 - tm * 0.8) - 0.5, 0.12) * smoothstep(0.02, 0.2, r);
		m *= 0.5 + 0.5 * kick;
	} else if (md == 2) {
		// fumee monochrome lente
		float n = fbm(p * 2.2 + vec2(tm * 0.15, -tm * 0.08));
		m = smoothstep(0.45, 0.85, n) * (0.35 + 0.65 * kick);
	} else if (md == 3) {
		// colonnes qui chassent sur le temps
		float c = floor(uv.x * 16.0);
		float step_ = floor(tm * 150.0 / 60.0 * 2.0);
		m = step(0.5, fract(sin(c * 12.9 + step_ * 7.1) * 431.7)) * (0.25 + 0.75 * kick);
		m *= step(0.1, fract(uv.x * 16.0)) ;
	} else if (md == 4) {
		// triangle en rotation (contour fin)
		float a = tm * 0.4;
		vec2 q = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * p;
		float d = max(abs(q.x) * 0.866 + q.y * 0.5, -q.y) - (0.28 + 0.06 * kick);
		m = line(d, 0.02) + line(d + 0.09, 0.012) * 0.5;
	} else if (md == 5) {
		// oscilloscope : signal qui suit la basse
		float w = sin(p.x * 18.0 + tm * 6.0) * 0.12 * (0.2 + bass) + sin(p.x * 47.0 - tm * 11.0) * 0.04 * bass;
		m = line(p.y - w, 0.02 + 0.02 * kick) + line(p.y - w * 0.6, 0.008) * 0.4;
	} else if (md == 6) {
		// champ de points qui filent vers l'exterieur
		vec2 g = floor(p * 18.0);
		float h = hash(g);
		float tw = fract(h * 7.0 + tm * (0.3 + h));
		m = step(0.82, h) * smoothstep(0.0, 0.2, tw) * smoothstep(1.0, 0.5, tw);
		m *= 0.6 + 0.4 * kick;
	} else {
		// damier noir : blackout sur le kick
		vec2 g2 = floor(p * vec2(6.0, 6.0));
		float ch = mod(g2.x + g2.y + floor(tm * 150.0 / 60.0), 2.0);
		m = ch * (1.0 - kick * 0.85);
	}
	vec3 c = mix(col, col2, clamp(m * 0.8 - 0.2, 0.0, 1.0)) * m;
	// drop : flash blanc puis strobe inverse
	if (drop > 0.0) {
		float fl = smoothstep(2.0, 2.5, drop);
		float strobe = step(0.5, fract(tm * 9.0));
		c = mix(c, vec3(1.0) * strobe * (1.0 - m), smoothstep(0.0, 0.6, drop) * (1.0 - fl)) + fl;
	}
	ALBEDO = c * (0.35 + 0.9 * energy) * (0.2 + 0.8 * pix) * 1.4;
}
"""

const POST_SHADER := """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float aberration = 0.0;
uniform float vignette = 0.45;
uniform float flash = 0.0;
uniform float tm = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - 0.5;
	float ab = aberration * 0.012;
	vec3 c;
	c.r = texture(screen, uv + d * ab).r;
	c.g = texture(screen, uv).g;
	c.b = texture(screen, uv - d * ab).b;
	float v = 1.0 - smoothstep(0.35, 0.95, length(d * vec2(1.25, 1.0))) * vignette;
	float grain = (fract(sin(dot(uv * (tm + 1.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.035;
	COLOR = vec4(c * v + grain + flash * 0.35, 1.0);
}
"""


# =====================================================================
# Construction
# =====================================================================

func build(v: Dictionary) -> void:
	venue = v
	size = v.size
	outdoor = v.outdoor
	center = v.get("center", false)
	q = Game.quality
	stage_w = 16.0 if v.far >= 2500 else 12.0
	stage_z = 0.0 if center else -size * 0.5 + 3.5
	rng.seed = hash(v.id)
	var bc: int = Game.booth.get("col", -1)
	booth_col = venue.color if bc < 0 else DJModel.NEON[bc]
	_env()
	Venues.build(self, v.id)
	if outdoor:
		_sky()
	if center:
		Venues.center_stage(self)
	else:
		_stage()
	_booth()
	_dj()
	_lights()
	if Game.has_gear("lasers") or demo:
		_lasers()
	if (Game.has_gear("ledwall") or demo) and not center:
		_led(Vector3(0, 3.8, stage_z - 3.9), Vector2(stage_w - 1.0, 4.4))
		if Game.booth.get("led_logo", true) and not demo:
			led_logo = _sign(Game.dj_name.to_upper(), Vector3(0, 3.8, stage_z - 3.85), Color.WHITE, 260)
	if Game.has_gear("lasers") and not demo and Game.booth.get("laser_name", true) and not center:
		laser_name = _sign(Game.dj_name.to_upper(), Vector3(0, minf(ceil_h, 9.0) - 1.2 if not outdoor else 9.5, stage_z - 3.7 if not outdoor else stage_z - 4.5), Color(0.2, 1, 0.3), 110)
		laser_name.outline_modulate = Color(0.1, 1, 0.2, 0.5)
	_effects()
	fx = ShowFX.new()
	add_child(fx)
	fx.setup(self)
	add_child(crowd)
	var count: int = v.crowd if q > 0 else int(v.crowd * 0.6)
	crowd.build(count, stage_z, size, outdoor, center, crowd_area)
	var far_n: int = int(v.far * [0.3, 0.65, 1.0][q])
	if far_n > 0:
		crowd.outdoor_field = outdoor
		crowd.build_far(far_spots, far_n, stage_z, crowd_area, center)
		var fe := crowd.field_extent
		if outdoor and fe.end.y > size * 0.8:
			# sol supplementaire sous le public qui deborde
			var gm: Material = Mats.sand() if v.id == "monegros" else (Mats.concrete() if v.id == "hartplaza" else Mats.grass())
			_box(Vector3(fe.size.x + 30.0, 0.2, fe.end.y - size * 0.6 + 20.0), Vector3(0, -0.13, (fe.end.y + size * 0.6) * 0.5 + 5.0), gm)
			far_depth = fe.end.y
	_cameras()


func _mat(c: Color, emit := 0.0, metal := 0.0, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m


func _box(sz: Vector3, pos: Vector3, mat: Material, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _cyl(r: float, h: float, pos: Vector3, mat: Material, parent: Node3D = self, r2 := -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r if r2 < 0.0 else r2
	c.height = h
	mi.mesh = c
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sphere(r: float, pos: Vector3, mat: Material, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	mi.mesh = s
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sign(text: String, pos: Vector3, col: Color, px := 200) -> Label3D:
	var l := Label3D.new()
	l.font = UITheme.font("head")
	l.text = text
	l.font_size = px
	l.pixel_size = 0.01
	l.modulate = col * 2.0
	l.outline_size = 12
	l.outline_modulate = Color(col, 0.35)
	l.shaded = false
	l.position = pos
	add_child(l)
	return l


func _env() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.012, 0.04) if outdoor else Color(0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.15, 0.15, 0.25)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.25
	env.tonemap_white = 12.0
	env.glow_enabled = true
	env.glow_intensity = 1.0
	env.glow_strength = 1.1
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.9
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.15
	env.adjustment_saturation = 1.25
	# etalonnage : ombres teintees de la couleur de la salle, hautes lumieres chaudes
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0))
	g.add_point(0.18, venue.color.darkened(0.82).lerp(Color(0.02, 0.03, 0.07), 0.5))
	g.add_point(0.55, Color(0.55, 0.55, 0.56))
	g.set_color(g.get_point_count() - 1, Color(1.0, 0.97, 0.92))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	gt.width = 256
	env.adjustment_color_correction = gt
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.08, 0.12)
	env.fog_density = 0.008
	if q >= 1:
		env.ssao_enabled = true
		env.ssao_radius = 1.2
		env.ssao_intensity = 2.5
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = 0.02
		env.volumetric_fog_albedo = Color(0.9, 0.9, 1.0)
		env.volumetric_fog_length = size * 1.4
		env.volumetric_fog_anisotropy = 0.4
	if q >= 2:
		env.ssr_enabled = not outdoor or venue.id == "rooftop"
		env.ssr_max_steps = 48
		env.ssil_enabled = true
		env.ssil_intensity = 1.2
	fog_base = 0.035 if Game.has_gear("smoke") or demo else 0.015
	var we := WorldEnvironment.new()
	we.environment = env
	var ca := CameraAttributesPractical.new()
	ca.auto_exposure_enabled = q >= 1
	ca.auto_exposure_scale = 0.5
	ca.auto_exposure_speed = 0.6
	ca.auto_exposure_min_sensitivity = 80.0
	ca.auto_exposure_max_sensitivity = 1200.0
	we.camera_attributes = ca
	add_child(we)


func _walls(h: float, mat: Material, ceiling := true) -> void:
	ceil_h = h
	_box(Vector3(size * 1.6, h, 0.4), Vector3(0, h / 2, -size * 0.7), mat)
	_box(Vector3(0.4, h, size * 1.4), Vector3(-size * 0.8, h / 2, 0), mat)
	_box(Vector3(0.4, h, size * 1.4), Vector3(size * 0.8, h / 2, 0), mat)
	_box(Vector3(size * 1.6, h, 0.4), Vector3(0, h / 2, size * 0.7), mat)
	if ceiling:
		_box(Vector3(size * 1.6, 0.4, size * 1.4), Vector3(0, h, 0), Mats.concrete(Color(0.08, 0.08, 0.08)))


# ---------- Feux de decor ----------

func _fire_emitter(pos: Vector3, scale: float, amount: int, continuous: bool) -> GPUParticles3D:
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.15 * scale
	m.direction = Vector3(0, 1, 0)
	m.spread = 12.0
	m.initial_velocity_min = 0.8 * scale
	m.initial_velocity_max = 1.8 * scale
	m.gravity = Vector3(0, 1.5 * scale, 0)
	m.scale_min = 0.5
	m.scale_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.1))
	var ct := CurveTexture.new()
	ct.curve = curve
	m.scale_curve = ct
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 0.95, 0.6, 1))
	ramp.add_point(0.35, Color(1, 0.45, 0.05, 0.9))
	ramp.add_point(0.7, Color(0.6, 0.1, 0.02, 0.5))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.1, 0.05, 0.05, 0))
	var gt := GradientTexture1D.new()
	gt.gradient = ramp
	m.color_ramp = gt
	var p := _particles(pos, amount, 0.9, m, 0.7 * scale, Color(1, 0.7, 0.3), true)
	p.one_shot = not continuous
	p.explosiveness = 0.0 if continuous else 0.8
	p.emitting = continuous
	return p


func _decor_fire(pos: Vector3, scale := 1.0) -> void:
	_fire_emitter(pos, scale, 40, true)
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.5, 0.15)
	l.light_energy = 2.0 * scale
	l.omni_range = 6.0 * scale
	l.position = pos + Vector3(0, 0.6, 0)
	add_child(l)
	decor_fires.append(l)


func _barrel(pos: Vector3) -> void:
	_cyl(0.32, 0.9, pos + Vector3(0, 0.45, 0), Mats.metal(Color(0.3, 0.15, 0.08)))
	_decor_fire(pos + Vector3(0, 0.95, 0), 0.8)


# ---------- Decors ----------

func _sky() -> void:
	var mm := MultiMesh.new()
	var qm := SphereMesh.new()
	qm.radius = 0.25
	qm.height = 0.5
	qm.radial_segments = 4
	qm.rings = 2
	var m := _mat(Color(1, 1, 1), 3.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = m
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = qm
	mm.instance_count = 500
	for i in 500:
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(0.15, 1.0), rng.randf_range(-1, 1)).normalized()
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.4, 1.5)), d * 180.0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	add_child(mi)
	var mmat := _mat(Color(0.95, 0.93, 0.85), 2.0)
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sphere(8.0, Vector3(-90, 80, -140), mmat)


# ---------- Scene, booth, DJ ----------

func _stage() -> void:
	var sm := Mats.metal(Color(0.12, 0.12, 0.13))
	_box(Vector3(stage_w, 1.2, 6), Vector3(0, 0.6, stage_z - 1.0), sm)
	_box(Vector3(stage_w, 0.08, 0.1), Vector3(0, 1.22, stage_z + 2.0), _mat(venue.color, 4.0))
	var black := _mat(Color(0.03, 0.03, 0.03), 0.0, 0.2, 0.6)
	if venue.id != "teknival":
		for x in [-stage_w * 0.5 + 0.5, stage_w * 0.5 - 0.5]:
			for k in 3:
				var spk := _box(Vector3(1.6, 1.3, 1.2), Vector3(x, 1.85 + k * 1.32, stage_z + 1.2), black)
				for cz in [0.3, -0.25]:
					var cone := _cyl(0.3 if cz > 0 else 0.18, 0.05, Vector3(0, cz, 0.61), Mats.metal(Color(0.15, 0.15, 0.15)), spk)
					cone.rotation.x = PI / 2
	var tm := Mats.metal()
	_box(Vector3(stage_w + 1, 0.3, 0.3), Vector3(0, 6.2, stage_z + 1.5), tm)
	for x in [-stage_w * 0.5 - 0.3, stage_w * 0.5 + 0.3]:
		_box(Vector3(0.3, 6.2, 0.3), Vector3(x, 3.1, stage_z + 1.5), tm)


func _booth() -> void:
	var z := stage_z + 0.3
	_box(Vector3(3.4, 1.0, 1.0), Vector3(0, 1.7, z), Mats.metal(Color(0.06, 0.06, 0.07)))
	_box(Vector3(3.4, 0.03, 1.02), Vector3(0, 1.4, z + 0.5), _mat(booth_col, 3.0))
	_box(Vector3(0.03, 1.0, 1.02), Vector3(-1.7, 1.7, z), _mat(booth_col, 3.0))
	_box(Vector3(0.03, 1.0, 1.02), Vector3(1.7, 1.7, z), _mat(booth_col, 3.0))
	_sign(Game.dj_name.to_upper(), Vector3(0, 1.75, z + 0.52), booth_col, 40)
	var top := 2.2
	for s in [-1, 1]:
		var x: float = s * 1.0
		var cdj := _box(Vector3(0.8, 0.1, 0.9), Vector3(x, top + 0.05, z), _mat(Color(0.08, 0.08, 0.09), 0.0, 0.6, 0.4))
		var jog := _cyl(0.22, 0.04, Vector3(0, 0.07, 0.12), _mat(Color(0.25, 0.25, 0.28), 0.0, 0.9, 0.2), cdj)
		_box(Vector3(0.04, 0.02, 0.14), Vector3(0, 0.03, 0.12), _mat(Color(0.8, 0.8, 0.8), 2.0), jog)
		var ring := MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = 0.22
		tor.outer_radius = 0.245
		ring.mesh = tor
		ring.material_override = _mat(booth_col, 3.0)
		ring.position = Vector3(0, 0.06, 0.12)
		cdj.add_child(ring)
		jogs.append(jog)
		var scr := StandardMaterial3D.new()
		scr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		scr.albedo_color = Color(0.1, 0.5, 1.0)
		var screen := _box(Vector3(0.36, 0.2, 0.02), Vector3(0, 0.16, -0.32), scr, cdj)
		screen.rotation.x = -0.6
		screen_mats.append(scr)
		var pm := _mat(Color(0.1, 0.8, 0.2), 0.5)
		_cyl(0.045, 0.03, Vector3(-0.28, 0.06, 0.36), pm, cdj)
		play_mats.append(pm)
		_cyl(0.045, 0.03, Vector3(-0.28, 0.06, 0.24), _mat(Color(1, 0.5, 0), 1.5), cdj)
		for k in 8:
			_box(Vector3(0.05, 0.015, 0.04), Vector3(0.28, 0.055, -0.2 + k * 0.06), _mat(Color.from_hsv(k / 8.0, 0.8, 1.0), 1.5), cdj)
		anchors["jog%d" % (0 if s < 0 else 1)] = Vector3(x, top + 0.15, z + 0.12)
	var mx := _box(Vector3(0.55, 0.12, 0.8), Vector3(0, top + 0.06, z), _mat(Color(0.1, 0.1, 0.12), 0.0, 0.7, 0.3))
	anchors["mixer"] = Vector3(0, top + 0.18, z)
	for c in 2:
		var cx := -0.12 + c * 0.24
		for k in 3:
			var kn := _cyl(0.03, 0.04, Vector3(cx, 0.08, -0.28 + k * 0.12), _mat(Color(0.6, 0.6, 0.65), 0.0, 0.8, 0.3), mx)
			_box(Vector3(0.008, 0.01, 0.025), Vector3(0, 0.025, 0.012), _mat(Color.WHITE, 2.0), kn)
			knobs[c].append(kn)
		var fd := _box(Vector3(0.06, 0.04, 0.04), Vector3(cx, 0.08, 0.15), _mat(Color(0.85, 0.85, 0.9)), mx)
		ch_faders.append(fd)
		var vu := _box(Vector3(0.02, 0.01, 0.12), Vector3(cx + 0.07, 0.07, 0.0), _mat(Color(0.2, 1, 0.2), 4.0), mx)
		vus.append(vu)
	xf_cap = _box(Vector3(0.04, 0.04, 0.06), Vector3(0, 0.08, 0.33), _mat(Color(0.9, 0.9, 0.9)), mx)
	anchors["xf"] = Vector3(0, top + 0.18, z + 0.33)


func _dj() -> void:
	dj_root = Node3D.new()
	dj_root.position = Vector3(0, 1.2, stage_z - 0.5)
	add_child(dj_root)
	dj = DJModel.new()
	add_child(dj)
	dj.build(Game.avatar, booth_col)
	guest = DJModel.new()
	add_child(guest)
	guest.visible = false


func show_guest(on: bool, seed_v := 0) -> void:
	if on:
		var r := RandomNumberGenerator.new()
		r.seed = seed_v
		var a := {"skin": r.randi() % 4, "hair": r.randi() % 6, "hair_col": r.randi() % 8, "top": r.randi() % 3, "top_col": r.randi() % 8,
			"pants_col": r.randi() % 8, "phones": r.randi() % 8, "glasses": r.randf() < 0.4, "tattoo": r.randf() < 0.4, "chain": r.randf() < 0.3}
		guest.build(a, Color.from_hsv(r.randf(), 0.8, 1.0), 1)
	guest.visible = on


var sun: DirectionalLight3D


## Lever du soleil pendant un closing en plein air (k : 0 -> 1)
func sunrise(k: float) -> void:
	if not outdoor:
		return
	if not sun:
		sun = DirectionalLight3D.new()
		sun.light_color = Color(1.0, 0.6, 0.35)
		sun.shadow_enabled = q >= 1
		add_child(sun)
	var kk := smoothstep(0.1, 1.0, k)
	env.background_color = Color(0.01, 0.012, 0.04).lerp(Color(0.95, 0.62, 0.45), kk)
	env.ambient_light_color = Color(0.15, 0.15, 0.25).lerp(Color(0.9, 0.65, 0.5), kk)
	env.ambient_light_energy = 0.8 + kk * 1.2
	sun.light_energy = kk * 1.6
	sun.rotation = Vector3(-0.05 - kk * 0.35, PI * 0.85, 0)
	if env.volumetric_fog_enabled:
		env.volumetric_fog_albedo = Color(1, 1, 1).lerp(Color(1.0, 0.8, 0.65), kk)


func set_power(on: bool) -> void:
	power = on


func _lights() -> void:
	wash = OmniLight3D.new()
	wash.position = Vector3(0, 5, stage_z + 4)
	wash.omni_range = size * 1.2
	wash.light_color = venue.color
	wash.light_energy = 1.5
	add_child(wash)
	var n := (4 if q == 0 else 6) + int(size / 8.0)
	var rows := [6.0]
	if Game.has_gear("lightspro") or demo:
		rows.append(5.0)
	for ry in rows:
		for i in n:
			var s := SpotLight3D.new()
			var x := lerpf(-stage_w * 0.5, stage_w * 0.5, float(i) / maxf(n - 1, 1))
			s.position = Vector3(x, ry, stage_z + 1.5 + (0.0 if ry > 5.5 else -3.2))
			s.spot_range = size * 1.6
			s.spot_angle = 12.0
			s.light_energy = 6.0
			s.light_volumetric_fog_energy = 3.0
			add_child(s)
			spots.append(s)
			spot_targets.append(Vector2(-0.5, 0))
			spot_cur.append(Vector2(-0.5, 0))
			_box(Vector3(0.3, 0.3, 0.3), s.position + Vector3(0, 0.25, 0), _mat(Color(0.08, 0.08, 0.08)))
			# Faisceau visible
			var L := size * 0.9
			var cone := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.08
			cm.bottom_radius = tan(deg_to_rad(12.0)) * L * 0.9
			cm.height = L
			cm.radial_segments = 12
			cm.rings = 1
			cm.cap_top = false
			cm.cap_bottom = false
			cone.mesh = cm
			var bm := Mats.beam()
			cone.material_override = bm
			cone.rotation.x = PI / 2
			cone.position = Vector3(0, 0, -L / 2)
			cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cone.layers = 4
			s.add_child(cone)
			beams.append(bm)
	if q >= 2 and spots.size() > 2:
		spots[0].shadow_enabled = true
		spots[-1].shadow_enabled = true
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, 20, 0)
	key.light_energy = 0.25 if outdoor else 0.15
	key.shadow_enabled = q >= 1
	add_child(key)


func _lasers() -> void:
	var n := 12
	for i in n:
		var l := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.025, 0.025, size * 1.3)
		l.mesh = b
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(0.1, 1.0, 0.2)
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 8.0
		l.material_override = m
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pivot := Node3D.new()
		pivot.position = Vector3(lerpf(-4, 4, i / float(n - 1)), 6.0, stage_z + 1.6)
		add_child(pivot)
		pivot.add_child(l)
		l.position.z = size * 0.65
		lasers.append(l)


func _led(pos: Vector3, sz: Vector2) -> void:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	var lm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = LED_SHADER
	lm.shader = sh
	lm.set_shader_parameter("col", venue.color)
	lm.set_shader_parameter("aspect", sz.x / sz.y)
	mi.material_override = lm
	mi.position = pos
	add_child(mi)
	_box(Vector3(sz.x + 0.3, sz.y + 0.3, 0.2), pos - Vector3(0, 0, 0.12), _mat(Color(0.05, 0.05, 0.05)))
	led_mats.append(lm)


func _post() -> void:
	var cl := CanvasLayer.new()
	cl.layer = -1
	add_child(cl)
	var cr := ColorRect.new()
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = POST_SHADER
	post_mat.shader = sh
	cr.material = post_mat
	cl.add_child(cr)


# ---------- Particules ----------

func _particles(pos: Vector3, amount: int, life: float, mat: ParticleProcessMaterial, quad: float, col: Color, additive: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = maxi(int(amount * (0.5 if q == 0 else 1.0)), 4)
	p.lifetime = life
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.85
	p.process_material = mat
	p.position = pos
	p.visibility_aabb = AABB(Vector3(-25, -8, -25), Vector3(50, 40, 50))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var qm := QuadMesh.new()
	qm.size = Vector2(quad, quad)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = col
	m.albedo_texture = Mats.soft_tex()
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = m
	p.draw_pass_1 = qm
	add_child(p)
	return p


func _ramp(cols: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.set_color(0, cols[0])
	for k in range(1, cols.size() - 1):
		g.add_point(float(k) / (cols.size() - 1), cols[k])
	g.set_color(g.get_point_count() - 1, cols[-1])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	return gt


func _spark_mat(vel: Vector2, spread: float, grav: float, cols: Array) -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0, 1, 0)
	m.spread = spread
	m.initial_velocity_min = vel.x
	m.initial_velocity_max = vel.y
	m.gravity = Vector3(0, grav, 0)
	m.scale_min = 0.4
	m.scale_max = 1.0
	m.color_ramp = _ramp(cols)
	return m


func _effects() -> void:
	# CO2
	for x in [-stage_w * 0.4, -stage_w * 0.15, stage_w * 0.15, stage_w * 0.4]:
		var m := _spark_mat(Vector2(9, 13), 8.0, -2.0, [Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		m.direction = Vector3(0, 1, 0.15)
		m.damping_min = 3.0
		m.damping_max = 5.0
		m.scale_min = 0.6
		m.scale_max = 1.6
		co2.append(_particles(Vector3(x, 1.3, stage_z + 1.8), 70, 1.6, m, 0.9, Color(1, 1, 1, 0.45), false))
	# Machine a fumee
	if Game.has_gear("smoke") or demo:
		for s in [-1, 1]:
			var m := _spark_mat(Vector2(2, 4), 25.0, 0.05, [Color(0.85, 0.85, 0.95, 0.3), Color(0.85, 0.85, 0.95, 0)])
			m.direction = Vector3(-s * 0.6, 0.05, 1)
			m.damping_min = 0.5
			m.damping_max = 1.0
			m.scale_min = 2.0
			m.scale_max = 4.0
			var p := _particles(Vector3(s * stage_w * 0.45, 0.6, stage_z + 2.5), 60, 6.0, m, 2.5, Color(1, 1, 1, 0.4), false)
			p.explosiveness = 0.2
			puffers.append(p)
	if ceiling_co2:
		for k in 6:
			var m := _spark_mat(Vector2(6, 9), 10.0, 1.0, [Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
			m.direction = Vector3(0, -1, 0)
			m.damping_min = 2.0
			m.damping_max = 3.0
			m.scale_min = 0.8
			m.scale_max = 2.0
			var p := _particles(Vector3(lerpf(-size * 0.4, size * 0.4, k / 5.0), ceil_h - 0.6, stage_z + 7.0 + (k % 2) * 6.0), 80, 1.8, m, 1.2, Color(1, 1, 1, 0.5), false)
			co2.append(p)
	var fire_ok: bool = (Game.has_gear("pyro") or demo) and venue.id != "rex"
	if fire_ok:
		# Jets de flammes
		for x in [-stage_w * 0.5 + 0.8, -stage_w * 0.25, stage_w * 0.25, stage_w * 0.5 - 0.8]:
			var m := _spark_mat(Vector2(7, 10), 6.0, 2.0, [Color(1, 0.95, 0.5, 1), Color(1, 0.4, 0.05, 0.9), Color(0.3, 0.05, 0.0, 0)])
			m.scale_min = 0.6
			m.scale_max = 1.3
			var p := _particles(Vector3(x, 1.25, stage_z + 2.2), 120, 0.9, m, 1.0, Color(1, 0.6, 0.2), true)
			pyro.append(p)
			var fl := OmniLight3D.new()
			fl.light_color = Color(1, 0.5, 0.1)
			fl.light_energy = 0.0
			fl.omni_range = 12.0
			fl.position = Vector3(0, 3, 0)
			p.add_child(fl)
		# Boules de feu
		for x in [-stage_w * 0.5 - 1.0, stage_w * 0.5 + 1.0]:
			var m := _spark_mat(Vector2(2, 5), 180.0, 3.0, [Color(1, 1, 0.7, 1), Color(1, 0.5, 0.05, 0.9), Color(0.4, 0.08, 0.02, 0.5), Color(0.05, 0.05, 0.05, 0)])
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.6
			m.scale_min = 1.5
			m.scale_max = 3.0
			m.damping_min = 2.0
			m.damping_max = 3.0
			var p := _particles(Vector3(x, 4.0, stage_z + 1.5), 90, 1.4, m, 1.6, Color(1, 0.6, 0.2), true)
			p.explosiveness = 0.95
			fireballs.append(p)
		# Rampe de feu
		var nb := 8
		for k in nb:
			var x := lerpf(-stage_w * 0.45, stage_w * 0.45, k / float(nb - 1))
			var f := _fire_emitter(Vector3(x, 1.25, stage_z + 2.4), 1.3, 30, true)
			f.emitting = false
			flame_bar.append(f)
	# Sparkulars
	if Game.has_gear("sparks") or demo:
		for x in [-stage_w * 0.35, -stage_w * 0.1, stage_w * 0.1, stage_w * 0.35]:
			var m := _spark_mat(Vector2(5, 8), 10.0, -6.0, [Color(1, 1, 0.9, 1), Color(1, 0.8, 0.3, 1), Color(1, 0.5, 0.1, 0)])
			m.scale_min = 0.3
			m.scale_max = 0.6
			var p := _particles(Vector3(x, 1.25, stage_z + 2.0), 200, 1.4, m, 0.12, Color(1, 0.9, 0.6), true)
			p.explosiveness = 0.0
			p.one_shot = false
			p.emitting = false
			sparks.append(p)
	# Feux d'artifice (plein air)
	if (Game.has_gear("fireworks") or demo) and outdoor:
		for k in 6:
			var c := Color.from_hsv(rng.randf(), 0.8, 1.0)
			var m := _spark_mat(Vector2(8, 11), 180.0, -3.0, [Color(1, 1, 1, 1), c, Color(c, 0.6), Color(c, 0)])
			m.damping_min = 2.0
			m.damping_max = 3.0
			m.scale_min = 0.5
			m.scale_max = 1.0
			var p := _particles(Vector3.ZERO, 260, 2.2, m, 0.35, c, true)
			p.explosiveness = 1.0
			var fl := OmniLight3D.new()
			fl.light_color = c
			fl.light_energy = 0.0
			fl.omni_range = 60.0
			p.add_child(fl)
			fireworks.append(p)
	# Confettis
	if venue.far >= 2500 or venue.outdoor:
		var m := ParticleProcessMaterial.new()
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		m.emission_box_extents = Vector3(stage_w * 0.6, 0.5, 6.0)
		m.direction = Vector3(0, -1, 0)
		m.spread = 40.0
		m.initial_velocity_min = 0.5
		m.initial_velocity_max = 2.0
		m.gravity = Vector3(0, -1.6, 0)
		m.angular_velocity_min = -300.0
		m.angular_velocity_max = 300.0
		m.color_initial_ramp = _ramp([Color(1, 0.2, 0.3), Color(1, 0.9, 0.1), Color(0.2, 0.6, 1), Color(0.3, 1, 0.4)])
		confetti = GPUParticles3D.new()
		confetti.amount = 600 if q > 0 else 250
		confetti.lifetime = 6.0
		confetti.one_shot = true
		confetti.emitting = false
		confetti.explosiveness = 0.9
		confetti.process_material = m
		confetti.position = Vector3(0, 11, stage_z + 9)
		confetti.visibility_aabb = AABB(Vector3(-30, -15, -15), Vector3(60, 30, 30))
		var qm := QuadMesh.new()
		qm.size = Vector2(0.12, 0.08)
		var qmat := StandardMaterial3D.new()
		qmat.vertex_color_use_as_albedo = true
		qmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		qm.material = qmat
		confetti.draw_pass_1 = qm
		add_child(confetti)


func set_weather(w: String) -> void:
	if not outdoor or w == "":
		return
	if w in ["pluie", "neige"]:
		var snow := w == "neige"
		var m := ParticleProcessMaterial.new()
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		m.emission_box_extents = Vector3(size * 0.9, 0.5, size * 0.8)
		m.direction = Vector3(0.1 if snow else 0.05, -1, 0)
		m.spread = 8.0 if snow else 2.0
		m.initial_velocity_min = 1.0 if snow else 14.0
		m.initial_velocity_max = 2.0 if snow else 18.0
		m.gravity = Vector3(0, -0.5 if snow else -9.0, 0)
		var p := GPUParticles3D.new()
		p.amount = 3000 if q > 0 else 1200
		p.lifetime = 8.0 if snow else 1.4
		p.preprocess = p.lifetime
		p.process_material = m
		p.position = Vector3(0, 16, 0)
		p.visibility_aabb = AABB(Vector3(-size, -20, -size), Vector3(size * 2, 25, size * 2))
		var qm := QuadMesh.new()
		qm.size = Vector2(0.06, 0.06) if snow else Vector2(0.015, 0.4)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1, 1, 1, 0.9) if snow else Color(0.7, 0.8, 1.0, 0.35)
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if snow else BaseMaterial3D.BILLBOARD_FIXED_Y
		qm.material = mat
		p.draw_pass_1 = qm
		add_child(p)
		env.ambient_light_energy *= 0.8
		fog_base += 0.01
	elif w == "vent":
		for p in puffers:
			(p.process_material as ParticleProcessMaterial).gravity = Vector3(3.0, 0.05, 0)
		fog_base *= 0.6
	elif w == "canicule":
		env.adjustment_saturation = 1.35
		env.ambient_light_color = Color(0.3, 0.2, 0.15)


# ---------- Cameras ----------

func _cameras() -> void:
	for i in 6:
		var c := Camera3D.new()
		c.fov = 70 if i == 0 else 60
		add_child(c)
		cams.append(c)
	cams[0].cull_mask = 1
	cams[0].position = Vector3(0, 3.05, stage_z - 0.35)
	cams[0].look_at(Vector3(0, 0.9, stage_z + 6.0))
	free_target = Vector3(0, 2.0, stage_z + 3.0)
	tp_dist = minf(maxf(14.0, size * 0.6), _max_dist())
	free_dist = minf(free_dist, _max_dist())
	var dof := CameraAttributesPractical.new()
	dof.dof_blur_far_enabled = false
	dof.dof_blur_amount = 0.08
	cams[5].attributes = dof
	cam_mode = 5
	cams[cam_mode].current = true


func cycle_camera() -> String:
	cams[cam_mode].h_offset = 0.0
	cams[cam_mode].v_offset = 0.0
	cam_mode = (cam_mode + 1) % cams.size()
	cams[cam_mode].current = true
	return CAM_NAMES[cam_mode]


func _max_dist() -> float:
	return maxf(size * 2.0, far_depth * 0.8) if outdoor else size * 0.7 - 0.8 - stage_z


func zoom(d: float) -> void:
	tp_dist = clampf(tp_dist + d, 5.0, _max_dist())
	free_dist = clampf(free_dist + d * 1.5, 3.0, _max_dist())


func free_look(rel: Vector2, pan: bool) -> void:
	if cam_mode != 4:
		return
	if pan:
		var b := cams[4].global_transform.basis
		free_target += (-b.x * rel.x + b.y * rel.y) * 0.02
	else:
		free_yaw -= rel.x * 0.005
		free_pitch = clampf(free_pitch - rel.y * 0.005, -1.4, 0.2)


# =====================================================================
# Evenements
# =====================================================================

func on_drop(power: float) -> void:
	if fx:
		fx.on_drop(power)
	dj_drop_t = 0.0
	led_drop = 2.5
	_next_led()
	flash = 0.5
	strobe_time = 2.5
	shake = 0.25 + power * 0.35
	aberration = 1.0
	crowd.drop()
	for p in co2:
		p.restart()
	for p in pyro:
		p.restart()
		var fl := p.get_child(0) as OmniLight3D
		if fl:
			fl.light_energy = 6.0
	if power > 0.5:
		for p in fireballs:
			p.restart()
		flame_time = 2.5
		if confetti:
			confetti.restart()
		if fireworks.size() > 0:
			fw_queue.clear()
			for k in mini(int(2 + power * 4), fireworks.size()):
				fw_queue.append(k * 0.35)
	for p in sparks:
		p.emitting = true
	get_tree().create_timer(3.0).timeout.connect(func():
		for p in sparks:
			if is_instance_valid(p):
				p.emitting = false)
	fog_puff = 0.05
	_new_scene(true)
	director_shot = 4 if rng.randf() < 0.5 else 0
	director_t = 0.0
	director_beats = beat_count


func touch(side: int, what: String) -> void:
	touch_timer[side] = 0.8
	touch_pos[side] = anchors.get(what, anchors.get("mixer"))


func _new_scene(drop: bool) -> void:
	scene_beats = 0
	var pool := SCENES.duplicate()
	pool.erase(scene)
	if not drop:
		pool.erase("strobe")
	scene = "strobe" if drop and rng.randf() < 0.3 else pool[rng.randi() % pool.size()]
	var pals := Venues.palettes(venue.id)
	palette = pals[rng.randi() % pals.size()]
	laser_mode = LASER_MODES[rng.randi() % LASER_MODES.size()]
	for i in spots.size():
		spot_targets[i] = Vector2(rng.randf_range(-0.9, -0.2), rng.randf_range(-0.9, 0.9))


# =====================================================================
# Mise a jour
# =====================================================================

## st : {energy, beat, bass, playing, ratio, buildup, silence, decks:[...], xf}
func update(delta: float, st: Dictionary) -> void:
	t += delta
	var e: float = st.energy / 100.0
	var beat: float = st.beat
	var playing: bool = st.playing
	var bass: float = st.bass
	var buildup: bool = st.buildup
	var pulse := pow(1.0 - beat, 3.0) if playing else 0.0

	if playing and beat < last_phase - 0.5:
		beat_count += 1
		scene_beats += 1
		if scene_beats >= (32 if e > 0.6 else 64):
			_new_scene(false)
		if scene == "random" and spots.size() > 0:
			var i := rng.randi() % spots.size()
			spot_targets[i] = Vector2(rng.randf_range(-0.9, -0.15), rng.randf_range(-0.9, 0.9))
		# Rampe de feu sur le 1er temps toutes les 8 mesures quand la foule est a fond
		if e > 0.9 and beat_count % 32 == 0 and flame_bar.size() > 0:
			flame_time = maxf(flame_time, 1.6)
		if e > 0.85 and beat_count % 16 == 0 and sparks.size() > 0:
			for p in sparks:
				p.emitting = true
			get_tree().create_timer(1.5).timeout.connect(func():
				for p in sparks:
					if is_instance_valid(p):
						p.emitting = false)
	last_phase = beat
	flash = maxf(flash - delta, 0.0)
	if storm > 0.0:
		storm -= delta
		if randf() < delta * 0.7:
			flash = 1.0
	strobe_time = maxf(strobe_time - delta, 0.0)
	flame_time = maxf(flame_time - delta, 0.0)
	shake = maxf(shake - delta * 0.8, 0.0)
	aberration = maxf(aberration - delta * 1.5, 0.0)

	crowd.update(delta, e, beat, playing, st.ratio, buildup)
	_update_lights(delta, e, beat, pulse, bass, playing, buildup, st.silence)
	if fx:
		fx.update(delta, e, beat, pulse, playing, buildup, palette)
	_update_fx(delta, e, buildup, playing, pulse)
	_update_booth(delta, st, pulse, e)
	_update_dj(delta, st, pulse, e)
	_update_cams(delta, pulse, e, beat)
	for pm in pulse_mats:
		pm.set_shader_parameter("bass", clampf(bass * 2.0, 0.0, 1.0) if power else 0.0)
		pm.set_shader_parameter("beat", beat)
		pm.set_shader_parameter("tm", t)
		pm.set_shader_parameter("energy", e if power else 0.0)
	for mv in movers:
		mv.call(delta, e, pulse)
	crowd.set_far_beat(beat, e if playing else 0.05)
	crowd.set_far_rim(palette[0])
	for sp in spinners:
		if sp.get_parent() == self:
			sp.rotation.y += delta * (0.2 + e * 0.6)
			sp.rotation.x = PI / 2 + sin(t * 0.5) * 0.15
		else:
			sp.rotation.y += delta * (2.0 + e * 6.0)


func _update_lights(delta: float, e: float, beat: float, pulse: float, bass: float, playing: bool, buildup: bool, silence: bool) -> void:
	if led_logo:
		led_logo.modulate = Color(1, 1, 1, 0.4 + 0.6 * pulse) * (2.0 if e > 0.6 else 1.0)
		led_logo.visible = power and fmod(t, 16.0) > 10.0
	if laser_name:
		laser_name.visible = power and playing and e > 0.75 and fmod(t, 24.0) < 6.0 and randf() > 0.05
		laser_name.modulate = palette[0].lerp(Color(0.2, 1, 0.3), 0.5) * 3.0
	if not power:
		wash.light_energy = 0.0
		for i in spots.size():
			spots[i].light_energy = 0.0
			beams[i].set_shader_parameter("intensity", 0.0)
		for l in lasers:
			l.visible = false
		for lm in led_mats:
			lm.set_shader_parameter("energy", 0.0)
			lm.set_shader_parameter("bass", 0.0)
		return
	var strobe_on := (strobe_time > 0.0 or (scene == "strobe" and e > 0.7)) and playing and fposmod(t * 14.0, 1.0) < 0.35
	wash.light_color = palette[0].lerp(venue.color, 0.5)
	wash.light_energy = 0.0 if silence else (0.4 + bass * 3.0 + pulse * 1.5 * e + flash * 8.0)
	if buildup:
		wash.light_energy = 0.2 + 0.3 * pulse
	var n := spots.size()
	for i in n:
		var s := spots[i]
		var aim := Vector2(-0.5, 0.0)
		var inten := (2.0 + 9.0 * pulse * e + bass * 4.0)
		var col: Color = palette[i % 2]
		match scene:
			"sweep":
				aim = Vector2(-0.45, sin(t * (0.5 + e * 0.8) + i * 0.25) * 0.8)
			"chase":
				aim = Vector2(-0.5, lerpf(-0.6, 0.6, float(i % 7) / 6.0))
				inten = 12.0 * e + 2.0 if (beat_count % n) == i or ((beat_count + n / 2) % n) == i else 0.4
			"fan":
				var open := 0.5 + 0.5 * sin(t * 0.9)
				aim = Vector2(-0.35 - 0.3 * pulse, lerpf(-0.9, 0.9, float(i) / maxf(n - 1, 1)) * open)
			"random":
				aim = spot_targets[i]
			"ballyhoo":
				aim = Vector2(-0.55 + cos(t * 2.0 + i) * 0.3, sin(t * 2.0 + i) * 0.8)
			"strobe":
				aim = Vector2(-0.4, lerpf(-0.7, 0.7, float(i) / maxf(n - 1, 1)))
				col = Color.WHITE
		if buildup:
			aim = Vector2(0.9 + sin(t * 3.0 + i) * 0.1, sin(t * 0.8 + i) * 0.3)
			inten = 1.5 + 6.0 * pulse
			col = Color(0.7, 0.8, 1.0)
		if not playing or silence:
			inten = 0.3
		if strobe_on:
			col = Color.WHITE
			inten = 14.0
		elif strobe_time > 0.0 or (scene == "strobe" and e > 0.7):
			inten *= 0.1
		if flash > 0.0:
			col = Color.WHITE
			inten = 14.0 * flash * 2.0
		spot_cur[i] = spot_cur[i].lerp(aim, minf(delta * (4.0 if scene == "random" else 6.0), 1.0))
		s.rotation = Vector3(spot_cur[i].x, spot_cur[i].y + PI, 0)
		s.light_color = col
		s.light_energy = inten
		beams[i].set_shader_parameter("col", col)
		beams[i].set_shader_parameter("intensity", clampf(inten / 8.0, 0.0, 1.6))
	var nl := lasers.size()
	for i in nl:
		var piv := lasers[i].get_parent() as Node3D
		var k := float(i) / maxf(nl - 1, 1)
		match laser_mode:
			"fan":
				piv.rotation = Vector3(0.12 + sin(t * 1.3 + i) * 0.1, sin(t * (0.8 + e * 1.5) + i * 0.7) * 0.7, 0)
			"sheet":
				piv.rotation = Vector3(0.05 + sin(t * 1.2) * 0.18, lerpf(-0.9, 0.9, k), 0)
			"tunnel":
				var a := k * TAU + t * (0.8 + e)
				piv.rotation = Vector3(0.1 + sin(a) * 0.25, cos(a) * 0.5, 0)
		lasers[i].visible = playing and not silence and not buildup and e > 0.35 and (pulse > 0.2 or e > 0.7 or laser_mode != "fan")
		var lm := lasers[i].material_override as StandardMaterial3D
		var lc: Color = palette[i % 2] if laser_mode != "sheet" else palette[0]
		lm.albedo_color = lc
		lm.emission = lc
	if beat_count - led_beats >= 16:
		_next_led()
	led_drop = maxf(led_drop - delta, 0.0)
	var mode := float(led_mode)
	for lm in led_mats:
		lm.set_shader_parameter("drop", led_drop)
		lm.set_shader_parameter("beat", beat)
		lm.set_shader_parameter("energy", 0.1 if silence else e)
		lm.set_shader_parameter("bass", clampf(bass * 2.0, 0.0, 1.0))
		lm.set_shader_parameter("tm", t)
		lm.set_shader_parameter("mode", mode)
		lm.set_shader_parameter("col", palette[0])
		lm.set_shader_parameter("col2", palette[1])


func _update_fx(delta: float, e: float, buildup: bool, playing: bool, pulse: float) -> void:
	for p in pyro:
		var fl := p.get_child(0) as OmniLight3D
		if fl:
			fl.light_energy = maxf(fl.light_energy - delta * 8.0, 0.0)
	for f in flame_bar:
		f.emitting = flame_time > 0.0
	for l in decor_fires:
		l.light_energy = 1.6 + sin(t * 17.0 + l.position.x) * 0.4 + sin(t * 31.0 + l.position.z) * 0.3
	# File des feux d'artifice
	for k in range(fw_queue.size() - 1, -1, -1):
		fw_queue[k] -= delta
		if fw_queue[k] <= 0.0:
			var p := fireworks[k]
			p.position = Vector3(rng.randf_range(-size * 0.6, size * 0.6), rng.randf_range(22, 34), stage_z + rng.randf_range(-12, 6))
			p.restart()
			var fl := p.get_child(0) as OmniLight3D
			fl.light_energy = 10.0
			fw_queue.remove_at(k)
	for p in fireworks:
		var fl := p.get_child(0) as OmniLight3D
		fl.light_energy = maxf(fl.light_energy - delta * 6.0, 0.0)
	# Brouillard
	fog_puff = maxf(fog_puff - delta * 0.01, 0.0)
	var target := fog_base + 0.025 * e + (0.02 if buildup else 0.0) + fog_puff
	if env.volumetric_fog_enabled:
		env.volumetric_fog_density = lerpf(env.volumetric_fog_density, target, delta * 0.8)
		env.volumetric_fog_albedo = Color(0.9, 0.9, 1.0).lerp(palette[0], 0.15)
	env.fog_density = 0.004 + target * 0.25
	if puffers.size() > 0 and playing:
		puff_timer -= delta
		if puff_timer <= 0.0 or (buildup and puff_timer < 8.0):
			puff_timer = rng.randf_range(18.0, 30.0)
			fog_puff = maxf(fog_puff, 0.03)
			for p in puffers:
				p.restart()
	if post_mat:
		post_mat.set_shader_parameter("aberration", aberration + pulse * 0.15 * e)
		post_mat.set_shader_parameter("flash", flash)
		post_mat.set_shader_parameter("tm", fmod(t, 100.0))


func _update_booth(delta: float, st: Dictionary, pulse: float, e: float) -> void:
	var dk: Array = st.decks
	for i in mini(dk.size(), 2):
		var d: Dictionary = dk[i]
		if d.playing:
			jogs[i].rotation.y += delta * 3.5 * d.get("pitch", 1.0)
		play_mats[i].emission_energy_multiplier = 3.0 if d.playing and pulse > 0.4 else (1.5 if d.playing else 0.2)
		screen_mats[i].albedo_color = Color(0.1, 0.5, 1.0) if d.loaded else Color(0.02, 0.02, 0.05)
		ch_faders[i].position.z = lerpf(0.28, 0.02, d.fader)
		var eqv := [d.eq.high, d.eq.mid, d.eq.low]
		for k in 3:
			(knobs[i][k] as Node3D).rotation.y = -eqv[k] / 26.0 * 2.3
		vus[i].scale.z = clampf(d.out * (0.4 + pulse), 0.05, 1.0)
	xf_cap.position.x = lerpf(-0.18, 0.18, st.xf)


const DJ_MOVES := ["decks", "decks", "headbang", "pump", "hands_up", "point", "wave", "jump"]
var dj_move := "decks"
var dj_move_beats := 0
var dj_drop_t := -1.0


func _pick_dj_move(e: float) -> void:
	dj_move_beats = beat_count
	var pool: Array = ["decks", "headbang"]
	if e > 0.45:
		pool += ["pump", "point", "wave"]
	if e > 0.7:
		pool += ["hands_up", "jump", "headbang"]
	var prev := dj_move
	while dj_move == prev and pool.size() > 1:
		dj_move = pool[rng.randi() % pool.size()]


func _update_dj(delta: float, st: Dictionary, pulse: float, e: float) -> void:
	var targets := [Vector3.ZERO, Vector3.ZERO]
	var P := dj_root.position + Vector3(0, 1.0, 0)
	if beat_count - dj_move_beats >= 8 + (rng.randi() % 2) * 8:
		_pick_dj_move(e if st.playing else 0.0)
	var fx := {}
	var crouch := 0.0
	var beat: float = st.get("beat", 0.0)
	var mixer: Vector3 = anchors["mixer"]
	var jog: Vector3 = anchors["jog0"]
	var move := dj_move if st.playing else "decks"
	if st.get("buildup", false) and st.playing and dj_drop_t < 0.0:
		move = "build"
	# --- animation speciale de drop (prioritaire)
	if dj_drop_t >= 0.0:
		dj_drop_t += delta
		var u := dj_drop_t
		if u < 0.3:
			crouch = 0.28 * (u / 0.3)
			targets = [P + Vector3(-0.25, 0.35, 0.25), P + Vector3(0.25, 0.35, 0.25)]
		elif u < 1.1:
			var k := (u - 0.3) / 0.8
			fx.lift = sin(k * PI) * 0.38
			fx.tilt = -0.18
			fx.arm_speed = 18.0
			targets = [P + Vector3(-0.75, 1.75, 0.25), P + Vector3(0.75, 1.75, 0.25)]
		elif u < 3.2:
			fx.nod = 2.6
			fx.tilt = 0.25 * pulse
			fx.arm_speed = 16.0
			var pump := 0.2 * pulse
			targets = [P + Vector3(-0.32, 1.45 + pump, 0.2), P + Vector3(0.32, 1.45 + pump, 0.2)]
		else:
			dj_drop_t = -1.0
			_pick_dj_move(e)
	if dj_drop_t < 0.0:
		match move:
			"build":
				# la montee : il leve lentement un bras et fait monter la tension
				var bp := fposmod(t * 0.3, 1.0)
				targets = [mixer + Vector3(0.05, 0, 0), P + Vector3(0.3, 0.9 + bp * 0.7, 0.35)]
				fx.nod = 0.4
			"headbang":
				targets = [jog, mixer]
				fx.nod = 2.8
				fx.tilt = 0.2 + pulse * 0.15
			"pump":
				targets = [mixer, P + Vector3(0.3, 1.45 + pulse * 0.25, 0.15)]
				fx.nod = 1.6
			"hands_up":
				var cl := 0.14 + 0.28 * (1.0 - pulse)
				targets = [P + Vector3(-cl, 1.6, 0.2), P + Vector3(cl, 1.6, 0.2)]
				fx.arm_speed = 16.0
			"point":
				targets = [mixer, P + Vector3(0.2, 0.85 + pulse * 0.08, 0.7 + pulse * 0.1)]
				fx.nod = 1.4
			"wave":
				targets = [jog, P + Vector3(0.25 + sin(t * PI * 150.0 / 60.0 * 0.5) * 0.4, 1.5, 0.2)]
			"jump":
				fx.lift = maxf(sin(beat * TAU * 0.5) , 0.0) * 0.12 * e
				targets = [P + Vector3(-0.3, 1.5 + pulse * 0.15, 0.2), P + Vector3(0.3, 1.5 + pulse * 0.15, 0.2)]
			_:
				targets = [jog + Vector3(sin(t * 2.0) * 0.04, 0, cos(t * 1.7) * 0.04), mixer + Vector3(sin(t * 2.0 + 1.0) * 0.04, 0, cos(t * 1.7 + 1.0) * 0.04)]
	# le joueur touche un controle : la main va dessus
	for s in 2:
		touch_timer[s] = maxf(touch_timer[s] - delta, 0.0)
		if touch_timer[s] > 0.0:
			targets[s] = touch_pos[s]
	if guest.visible:
		targets[1] = mixer + Vector3(-0.15, 0, 0)
	var feet := dj_root.position + (Vector3(-0.45, 0, 0) if guest.visible else Vector3.ZERO)
	dj.pose(delta, feet, sin(t * 0.7) * 0.12, targets, pulse, e, crouch, fx)
	if guest.visible:
		var gt := [anchors["mixer"] + Vector3(0.12, 0, 0), anchors["jog1"]]
		if e > 0.8 and st.playing:
			gt[0] = dj_root.position + Vector3(0.9, 2.5 + pulse * 0.2, 0.2)
		guest.pose(delta, dj_root.position + Vector3(0.75, 0, 0), sin(t * 0.9 + 1.0) * 0.15, gt, pulse, e)


## Realisateur : plans de type retransmission, coupe toutes les 8 mesures et sur les drops
func _director(delta: float, c: Camera3D, pulse: float, e: float, beat: float) -> void:
	director_t += delta
	if beat_count - director_beats >= 16 or director_t > 14.0:
		_cut()
	var u := director_t
	var dj := dj_root.position + Vector3(0, 1.8, 0)
	var attrs := c.attributes as CameraAttributesPractical
	attrs.dof_blur_far_enabled = false
	var md := _max_dist()
	match director_shot:
		0:  # plan large depuis le fond, lent travelling
			c.position = Vector3(sin(u * 0.05) * size * 0.3, minf(5.0 + size * 0.12, ceil_h - 0.8), stage_z + minf(size * 0.75, md))
			c.look_at(Vector3(0, 2.5, stage_z))
		1:  # contre-plongee depuis le bord de scene
			c.position = Vector3(-4.0 + u * 0.25, 1.3, stage_z + 4.2)
			c.look_at(dj + Vector3(0, 0.6, 0))
		2:  # gros plan DJ avec flou d'arriere-plan
			c.position = dj + Vector3(1.4 - u * 0.05, 0.25, 2.4)
			c.look_at(dj)
			attrs.dof_blur_far_enabled = q >= 1
			attrs.dof_blur_far_distance = 3.2
			attrs.dof_blur_far_transition = 4.0
		3:  # depuis la foule, camera epaule
			c.position = Vector3(2.0 + sin(u * 0.7) * 0.3, (2.1 if venue.far < 2000 else 2.9) + absf(sin(beat * PI)) * 0.08 * e, stage_z + minf(9.0, md - 0.5))
			c.look_at(dj + Vector3(0, 0.5, 0))
		4:  # grue au-dessus du public
			var a := u * 0.08
			c.position = Vector3(sin(a) * size * 0.35, minf(size * 0.45, ceil_h - 0.8), stage_z + minf(size * 0.4, md) + cos(a) * 3.0)
			c.look_at(Vector3(0, 0, stage_z + size * 0.15))
		5:  # cote du booth, le DJ face a la foule
			c.position = Vector3(4.0, 2.7, stage_z - 0.2 + u * 0.08)
			c.look_at(Vector3(0, 2.2, stage_z + 4.0))
	# transition douce depuis le plan precedent
	var keep_look := c.global_transform
	c.position = _inside(c.position)
	if c.position.distance_to(keep_look.origin) > 0.01:
		c.look_at(c.position - keep_look.basis.z)
	if dir_blend < 1.0:
		dir_blend = minf(dir_blend + delta / 1.4, 1.0)
		var k := dir_blend * dir_blend * (3.0 - 2.0 * dir_blend)
		c.global_transform = dir_from.interpolate_with(c.global_transform, k)


var dir_from := Transform3D()
var dir_blend := 1.0


## Garde la camera a l'interieur de la salle (pas de traversee des murs)
func _inside(pos: Vector3) -> Vector3:
	pos.y = clampf(pos.y, 0.35, ceil_h - 0.45)
	if outdoor:
		return pos
	if center:
		var r := Vector2(pos.x, pos.z)
		var lim := size * 0.95
		if r.length() > lim:
			r = r.normalized() * lim
		return Vector3(r.x, pos.y, r.y)
	pos.x = clampf(pos.x, -size * 0.8 + 0.6, size * 0.8 - 0.6)
	pos.z = clampf(pos.z, -size * 0.7 + 0.6, size * 0.7 - 0.6)
	return pos


func _cut() -> void:
	dir_from = cams[5].global_transform
	dir_blend = 0.0
	director_beats = beat_count
	director_t = 0.0
	var prev := director_shot
	while director_shot == prev:
		director_shot = rng.randi() % 6


func _update_cams(delta: float, pulse: float, e: float, beat: float) -> void:
	var c := cams[cam_mode]
	match cam_mode:
		0:
			c.position.y = 3.05 - pulse * 0.02 * e
		1:
			tp_angle += delta * (0.12 if demo else 0.08)
			c.position = _inside(Vector3(sin(tp_angle) * tp_dist * 0.8, minf(4.5 + size * 0.1 + sin(t * 0.2), ceil_h - 0.5), stage_z + tp_dist))
			c.look_at(Vector3(0, 2.5, stage_z))
		2:
			c.position = Vector3(sin(t * 0.1) * 2.0, 2.25 + absf(sin(beat * PI)) * 0.12 * e, stage_z + 9.0)
			c.look_at(Vector3(0, 2.8, stage_z))
		3:
			var a := t * 0.05
			c.position = _inside(Vector3(sin(a) * size * 0.4, minf(size * 0.7, ceil_h - 0.6), minf(stage_z + size * 0.6 + cos(a) * size * 0.2, stage_z + _max_dist())))
			c.look_at(Vector3(0, 0, stage_z + size * 0.25))
		5:
			_director(delta, c, pulse, e, beat)
		4:
			var dir := Vector3(sin(free_yaw) * cos(free_pitch), -sin(free_pitch), cos(free_yaw) * cos(free_pitch))
			c.position = _inside(free_target + dir * free_dist)
			if c.position.distance_to(free_target) > 0.05:
				c.look_at(free_target)
	c.h_offset = (rng.randf() - 0.5) * shake * 0.3
	c.v_offset = (rng.randf() - 0.5) * shake * 0.3
