class_name Synth
extends RefCounted
## Generateur hardtechno : morceaux arranges (intro, main, breakdown, drop) + samples des pads.

const SR := 44100
const VERSION := 2

# lead : acid | hoover | screech | none   kick : punch | hard | distorted
const PRESETS := [
	{"name": "Kick Storm", "bpm": 150.0, "seed": 11, "drive": 7.0, "root": 49.0, "lead": "acid", "kick": "punch"},
	{"name": "Bunker Pressure", "bpm": 152.0, "seed": 23, "drive": 9.0, "root": 46.0, "lead": "none", "kick": "hard"},
	{"name": "Concrete Rumble", "bpm": 155.0, "seed": 37, "drive": 6.0, "root": 52.0, "lead": "acid", "kick": "punch"},
	{"name": "Acid Warhead", "bpm": 148.0, "seed": 41, "drive": 8.0, "root": 44.0, "lead": "acid", "kick": "distorted"},
	{"name": "Stroboscope", "bpm": 158.0, "seed": 59, "drive": 10.0, "root": 47.0, "lead": "screech", "kick": "hard"},
	{"name": "Nuit Blanche", "bpm": 150.0, "seed": 73, "drive": 5.0, "root": 55.0, "lead": "hoover", "kick": "punch"},
	{"name": "Hoover Riot", "bpm": 154.0, "seed": 81, "drive": 9.0, "root": 46.0, "lead": "hoover", "kick": "distorted"},
	{"name": "Sirene Industrielle", "bpm": 156.0, "seed": 97, "drive": 11.0, "root": 43.0, "lead": "screech", "kick": "distorted"},
	{"name": "Tunnel 02", "bpm": 150.0, "seed": 103, "drive": 8.0, "root": 50.0, "lead": "none", "kick": "punch"},
	{"name": "Rave Alarm", "bpm": 160.0, "seed": 117, "drive": 10.0, "root": 48.0, "lead": "hoover", "kick": "hard"},
	{"name": "Acide Sulfurique", "bpm": 153.0, "seed": 131, "drive": 7.0, "root": 45.0, "lead": "acid", "kick": "hard"},
	{"name": "Beton Arme", "bpm": 157.0, "seed": 149, "drive": 12.0, "root": 42.0, "lead": "none", "kick": "distorted"},
	{"name": "Laser Cult", "bpm": 151.0, "seed": 163, "drive": 8.0, "root": 51.0, "lead": "screech", "kick": "punch"},
	{"name": "Dernier Metro", "bpm": 149.0, "seed": 179, "drive": 6.5, "root": 53.0, "lead": "hoover", "kick": "punch"},
]

# Sections sur 16 mesures : 0-3 intro, 4-9 main, 10-11 breakdown, 12-15 drop
const BARS := 16


static func render(p: Dictionary) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = p.seed
	var spb: float = 60.0 / p.bpm
	var step := spb / 4.0
	var total := int(BARS * 4 * spb * SR)
	var buf := PackedFloat32Array()
	buf.resize(total)

	var kick := _kick(p.kick, p.drive, rng)
	var rum := _rumble(p.root, spb, p.drive)
	var hat_o := _hat(0.12, 22.0, rng)
	var hat_c := _hat(0.04, 70.0, rng)
	var clap := _clap(rng)
	var snare := _clap(rng, 0.09)
	var metal := _metal(rng)
	var rum_pat := [0, 1, 1, 1] if rng.randf() < 0.6 else [0, 0, 1, 1]
	var clap_on := rng.randf() < 0.75
	var metal_pat := []
	for s in 16:
		metal_pat.append(rng.randf() < 0.25)

	for bar in BARS:
		var brk := bar == 10 or bar == 11
		for beat in 4:
			var t0 := ((bar * 4 + beat) * spb)
			if not brk:
				_add(buf, kick, int(t0 * SR), 1.0)
			for s in 4:
				var ts := t0 + s * step
				var i16 := beat * 4 + s
				if not brk and rum_pat[s] == 1:
					_add(buf, rum, int(ts * SR), 0.55)
				if s == 2 and bar >= 4 and not brk:
					_add(buf, hat_o, int(ts * SR), 0.22)
				elif bar >= 2 and not brk:
					_add(buf, hat_c, int(ts * SR), 0.10)
				if p.lead == "none" and bar >= 4 and not brk and metal_pat[i16]:
					_add(buf, metal, int(ts * SR), 0.3)
				# roulement de caisse claire dans la 2e mesure du breakdown
				if bar == 11:
					var dens := 1 if beat < 2 else 2
					for r in dens:
						_add(buf, snare, int((ts + r * step / dens) * SR), 0.12 + 0.08 * beat)
			if clap_on and bar >= 4 and not brk and (beat == 1 or beat == 3):
				_add(buf, clap, int(t0 * SR), 0.35)

	_riser(buf, int(10 * 4 * spb * SR), int(12 * 4 * spb * SR), rng)
	match p.lead:
		"acid": _acid(buf, p, spb, rng)
		"hoover": _hoover(buf, p, spb, rng)
		"screech": _screech(buf, p, spb, rng)
	return to_wav(buf, true)


# Arrangement personnalise (studio) : gain du lead et breakdown par mesure
static var custom_gain := PackedFloat32Array()
static var custom_brk := PackedByteArray()


static func _g(bar: int) -> float:
	if custom_gain.size() > 0:
		return custom_gain[bar] if bar < custom_gain.size() else 0.0
	return _gain_for_bar(bar)


static func _brk(bar: int) -> bool:
	if custom_brk.size() > 0:
		return bar < custom_brk.size() and custom_brk[bar] == 1
	return bar == 10 or bar == 11


static func _nbars() -> int:
	return custom_gain.size() if custom_gain.size() > 0 else BARS


static func _first_bar() -> int:
	if custom_gain.size() > 0:
		for k in custom_gain.size():
			if custom_gain[k] > 0.0:
				return k
		return custom_gain.size()
	return 4


# ---------- Studio : vrais samples (CC0) + arrangement libre ----------

const SAMPLES := {
	"kick_rawstyle": "Kick rawstyle", "kick_dist": "Kick distordu", "kick_punch": "Kick punchy", "kick_909": "Kick 909",
	"kick_deep": "Kick profond", "kick_tight": "Kick sec", "kick_boom": "Kick boom", "kick_synth": "Kick synthé",
}
const CLAPS := {"off": "Pas de clap", "clap_dist": "Clap distordu", "clap_909": "Clap 909", "synth": "Clap synthé"}
const PERCS := {"off": "Aucune", "ride": "Ride", "zap": "Zap", "rim": "Rimshot", "metal": "Métal industriel"}
static var _smp := {}


static func sample(id: String) -> PackedFloat32Array:
	if _smp.has(id):
		return _smp[id]
	var bytes := FileAccess.get_file_as_bytes("res://assets/samples/%s.pcm" % id)
	var out := PackedFloat32Array()
	out.resize(bytes.size() / 2)
	for i in out.size():
		out[i] = bytes.decode_s16(i * 2) / 32768.0
	_smp[id] = out
	return out


static func _drive_kick(src: PackedFloat32Array, drive: float) -> PackedFloat32Array:
	var out := src.duplicate()
	var d := 1.0 + drive * 0.35
	var norm := tanh(d)
	for i in out.size():
		out[i] = tanh(out[i] * d) / norm * 0.95
	return out


## p : bpm, root, drive, lead, seed, kick, kick_pat (16), rumble, hats, clap, perc, crash, sec [intro, main, break, drop]
static func render_custom(p: Dictionary) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = p.seed
	var spb: float = 60.0 / p.bpm
	var step := spb / 4.0
	var sec: Array = p.sec.duplicate()
	# un morceau jouable fait au moins 12 mesures
	if sec[0] + sec[1] + sec[2] + sec[3] < 12:
		sec[3] += 12 - (sec[0] + sec[1] + sec[2] + sec[3])
	var nb: int = sec[0] + sec[1] + sec[2] + sec[3]
	custom_gain.resize(nb)
	custom_brk.resize(nb)
	for bar in nb:
		var kind := 0 if bar < sec[0] else (1 if bar < sec[0] + sec[1] else (2 if bar < sec[0] + sec[1] + sec[2] else 3))
		custom_gain[bar] = [0.0, 0.8, 0.45, 1.0][kind]
		custom_brk[bar] = 1 if kind == 2 else 0
	var total := int(nb * 4 * spb * SR)
	var buf := PackedFloat32Array()
	buf.resize(total)
	var kick: PackedFloat32Array = _kick(p.kick.substr(6), p.drive, rng) if p.kick.begins_with("synth_") else _drive_kick(sample(p.kick), p.drive)
	var rum := _rumble(p.root, spb, p.drive)
	var hat_c := sample("hat_closed")
	var hat_o := sample("hat_open")
	var clap: PackedFloat32Array = _clap(rng) if p.clap == "synth" else (sample(p.clap) if p.clap != "off" else PackedFloat32Array())
	var perc: PackedFloat32Array = _metal(rng) if p.perc == "metal" else (sample(p.perc) if p.perc != "off" else PackedFloat32Array())
	var crash := sample("crash")
	var snare := _clap(rng, 0.09)
	var kp: Array = p.kick_pat
	var perc_pat := []
	for s in 16:
		perc_pat.append(rng.randf() < 0.3)
	for bar in nb:
		var brk := custom_brk[bar] == 1
		var intro: bool = bar < sec[0]
		var first_drop: bool = bar == sec[0] + sec[1] + sec[2]
		if p.crash and (first_drop or bar == sec[0]):
			_add(buf, crash, int(bar * 4 * spb * SR), 0.35)
		for beat in 4:
			var t0 := (bar * 4 + beat) * spb
			for s in 4:
				var i16 := beat * 4 + s
				var ts := t0 + s * step
				var at := int(ts * SR)
				if not brk and kp[i16] == 1:
					_add(buf, kick, at, 1.0)
				if not brk and not intro:
					match p.rumble:
						"roll":
							if s != 0: _add(buf, rum, at, 0.5)
						"offbeat":
							if s == 2: _add(buf, rum, at, 0.6)
				match p.hats:
					"classic":
						if not brk and s == 2: _add(buf, hat_o, at, 0.25)
					"busy":
						if not brk:
							_add(buf, hat_c, at, 0.18 if s % 2 == 1 else 0.1)
							if s == 2: _add(buf, hat_o, at, 0.22)
				if perc.size() > 0 and not brk and not intro and perc_pat[i16]:
					_add(buf, perc, at, 0.25)
				if brk and bar == sec[0] + sec[1] + sec[2] - 1:
					var dens := 1 if beat < 2 else 2
					for r in dens:
						_add(buf, snare, int((ts + r * step / dens) * SR), 0.12 + 0.08 * beat)
			if clap.size() > 0 and not brk and not intro and (beat == 1 or beat == 3):
				_add(buf, clap, int(t0 * SR), 0.4)
	if sec[2] > 0:
		_riser(buf, int((sec[0] + sec[1]) * 4 * spb * SR), int((sec[0] + sec[1] + sec[2]) * 4 * spb * SR), rng)
	match p.lead:
		"acid": _acid(buf, p, spb, rng)
		"hoover": _hoover(buf, p, spb, rng)
		"screech": _screech(buf, p, spb, rng)
	custom_gain.resize(0)
	custom_brk.resize(0)
	return to_wav(buf, true)


## Note de qualite d'une production (0-100) selon les choix et la demande
static func quality(p: Dictionary, want := {}) -> int:
	var q := 45.0
	var sec: Array = p.sec
	if sec[2] >= 2 and sec[2] <= 4: q += 10
	if sec[3] >= 4: q += 8
	if sec[0] >= 2 and sec[0] <= 8: q += 5
	var kicks := 0
	for v in p.kick_pat:
		kicks += v
	if kicks == 0: q -= 45
	if kicks >= 4 and kicks <= 6: q += 8
	if p.kick_pat[0] == 1 and p.kick_pat[4] == 1 and p.kick_pat[8] == 1 and p.kick_pat[12] == 1: q += 6
	if p.drive >= 5.0 and p.drive <= 11.0: q += 5
	if p.rumble != "off": q += 5
	if p.hats != "off": q += 3
	if p.clap != "off": q += 3
	if p.bpm >= 145 and p.bpm <= 165: q += 4
	if not want.is_empty():
		if want.get("lead", "") == p.lead: q += 10
		else: q -= 12
		if absf(want.get("bpm", p.bpm) - p.bpm) > 6.0: q -= 8
	return clampi(int(q), 0, 100)


static func _gain_for_bar(bar: int) -> float:
	if bar < 4: return 0.0
	if bar < 10: return 0.8
	if bar < 12: return 0.45
	return 1.0


static func _add(buf: PackedFloat32Array, src: PackedFloat32Array, at: int, g: float) -> void:
	var n := mini(src.size(), buf.size() - at)
	for i in n:
		buf[at + i] += src[i] * g


static func _kick(kind: String, drive: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.42 * SR)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	var dr := drive * (1.6 if kind == "distorted" else 1.0)
	var norm := tanh(dr)
	var top := 260.0 if kind == "hard" else 190.0
	var decay := 4.2 if kind == "distorted" else 5.5
	for i in n:
		var t := float(i) / SR
		var f := 46.0 + top * exp(-t * 32.0)
		ph += TAU * f / SR
		var env := exp(-t * decay)
		var x := sin(ph) * env
		if t < 0.005:
			x += rng.randf_range(-0.7, 0.7) * (1.0 - t / 0.005) * (1.6 if kind == "hard" else 1.0)
		if kind == "hard" and t < 0.03:
			x += sin(t * TAU * 1800.0) * (1.0 - t / 0.03) * 0.35
		out[i] = tanh(x * dr) / norm * 0.9
	return out


static func _rumble(root: float, spb: float, drive: float) -> PackedFloat32Array:
	var n := int(spb / 4.0 * SR)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / SR
		ph += TAU * root / SR
		var env := minf(t * 200.0, 1.0) * exp(-t * 9.0)
		out[i] = tanh((sin(ph) + 0.3 * sin(ph * 2.0)) * env * drive * 0.6) * 0.8
	return out


static func _hat(len_s: float, decay: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(len_s * SR)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in n:
		var w := rng.randf_range(-1.0, 1.0)
		lp += (w - lp) * 0.35
		out[i] = (w - lp) * exp(-float(i) / SR * decay)
	return out


static func _clap(rng: RandomNumberGenerator, len_s := 0.25) -> PackedFloat32Array:
	var n := int(len_s * SR)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	var bp := 0.0
	for i in n:
		var t := float(i) / SR
		var w := rng.randf_range(-1.0, 1.0)
		lp += (w - lp) * 0.5
		bp += ((w - lp) - bp) * 0.4
		var env := exp(-t * 14.0)
		for k in 3:
			var tk := t - k * 0.011
			if tk >= 0.0 and tk < 0.008:
				env = maxf(env, 1.0 - tk / 0.008)
		out[i] = bp * env * 1.6
	return out


static func _metal(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.12 * SR)
	var out := PackedFloat32Array()
	out.resize(n)
	var f1 := rng.randf_range(400, 900)
	var f2 := f1 * 1.41
	for i in n:
		var t := float(i) / SR
		out[i] = sin(TAU * f1 * t) * sin(TAU * f2 * t + 3.0 * sin(TAU * 90.0 * t)) * exp(-t * 30.0)
	return out


static func _riser(buf: PackedFloat32Array, i0: int, i1: int, rng: RandomNumberGenerator) -> void:
	var lp := 0.0
	var n := float(i1 - i0)
	for i in range(i0, mini(i1, buf.size())):
		var k := (i - i0) / n
		var w := rng.randf_range(-1.0, 1.0)
		lp += (w - lp) * (0.02 + 0.6 * k)
		buf[i] += (w - lp) * k * k * 0.35


static func _acid(buf: PackedFloat32Array, p: Dictionary, spb: float, rng: RandomNumberGenerator) -> void:
	var step := spb / 4.0
	var scale := [0, 0, 12, 3, 0, 7, 10, 12, 0, 15, 3, 0, 5, 12, 0, 10]
	var pat := []
	for s in 16:
		pat.append({"on": rng.randf() < 0.7, "note": scale[rng.randi() % scale.size()], "acc": rng.randf() < 0.3})
	var base: float = p.root * 2.0
	var bar_len := int(4 * spb * SR)
	var ph := 0.0
	var low := 0.0
	var band := 0.0
	for i in range(_first_bar() * bar_len, mini(_nbars() * bar_len, buf.size())):
		var bar := i / bar_len
		var g := _g(bar)
		var t := float(i) / SR
		var si := int(t / step)
		var st: Dictionary = pat[si % 16]
		var ts := t - si * step
		if not st.on:
			low *= 0.995
			band *= 0.995
			continue
		var f := base * pow(2.0, st.note / 12.0)
		ph = fmod(ph + f / SR, 1.0)
		var saw := ph * 2.0 - 1.0
		var env := exp(-ts * (6.0 if st.acc else 12.0))
		var sweep := 0.5 + 0.5 * sin(TAU * t / (spb * 16.0))
		var open := 0.3 if _brk(bar) else 1.0
		var cut := 250.0 + 2600.0 * env * (0.4 + sweep) * (1.5 if st.acc else 1.0) * open
		var fc := 2.0 * sin(PI * minf(cut, 8000.0) / SR)
		low += fc * band
		var high := saw - low - 0.12 * band
		band += fc * high
		buf[i] += tanh(low * 2.5) * 0.3 * g * minf(ts * 400.0, 1.0) * (1.0 if ts < step * 0.8 else 0.0)


static func _hoover(buf: PackedFloat32Array, p: Dictionary, spb: float, rng: RandomNumberGenerator) -> void:
	# accords de "hoover" : 3 dents de scie desaccordees avec glissando descendant
	var notes := [0, 0, 3, -2, 0, 5, 3, -2]
	var seq := []
	for k in 4:
		seq.append(notes[rng.randi() % notes.size()])
	var base: float = p.root * 4.0
	var bar_len := int(4 * spb * SR)
	var half := int(2 * spb * SR)
	var ph := [0.0, 0.0, 0.0]
	var det := [0.0, 0.007, -0.009]
	var lp := 0.0
	for i in range(_first_bar() * bar_len, mini(_nbars() * bar_len, buf.size())):
		var bar := i / bar_len
		var g := _g(bar)
		var hi := i / half
		var tn := float(i % half) / SR
		var note: int = seq[hi % 4]
		var glide := 1.0 + 0.35 * exp(-tn * 14.0)
		var f := base * pow(2.0, note / 12.0) * glide
		var x := 0.0
		for v in 3:
			ph[v] = fmod(ph[v] + f * (1.0 + det[v]) / SR, 1.0)
			x += (ph[v] * 2.0 - 1.0) * (0.6 if v == 0 else 0.4)
			x += (0.5 - absf(ph[v] - 0.5)) * 0.8
		var env := minf(tn * 60.0, 1.0) * (1.0 - smoothstep(spb * 1.7, spb * 2.0, tn))
		var c := 0.08 if _brk(bar) else 0.25
		lp += (x - lp) * c
		buf[i] += tanh(lp * 1.8) * 0.22 * g * env


static func _screech(buf: PackedFloat32Array, p: Dictionary, spb: float, rng: RandomNumberGenerator) -> void:
	var step := spb / 4.0
	var pat := []
	for s in 16:
		pat.append(rng.randf() < 0.35 or s % 4 == 2)
	var base: float = p.root * 16.0
	var bar_len := int(4 * spb * SR)
	var ph := 0.0
	var low := 0.0
	var band := 0.0
	for i in range(_first_bar() * bar_len, mini(_nbars() * bar_len, buf.size())):
		var bar := i / bar_len
		var g := _g(bar)
		var t := float(i) / SR
		var si := int(t / step)
		var ts := t - si * step
		if not pat[si % 16]:
			continue
		var f := base * (1.0 + 0.06 * sin(TAU * 7.0 * t)) * (1.0 + 0.5 * exp(-ts * 30.0))
		ph = fmod(ph + f / SR, 1.0)
		var sq := 1.0 if ph < 0.3 else -1.0
		var fc := 2.0 * sin(PI * (1200.0 + 2500.0 * exp(-ts * 10.0)) / SR)
		low += fc * band
		var high := sq - low - 0.05 * band
		band += fc * high
		var env := exp(-ts * 9.0) * minf(ts * 500.0, 1.0)
		buf[i] += tanh(band * 0.8) * 0.16 * g * env


# ---------- Pads ----------

const PADS := ["Sirene", "Airhorn", "Cris foule", "Laser", "Impact"]


static func render_pad(idx: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + idx
	var buf := PackedFloat32Array()
	match idx:
		0:  # sirene
			buf.resize(int(2.4 * SR))
			var ph := 0.0
			for i in buf.size():
				var t := float(i) / SR
				var f := 700.0 + 500.0 * (0.5 - 0.5 * cos(TAU * t / 1.2))
				ph = fmod(ph + f / SR, 1.0)
				buf[i] = (1.0 if ph < 0.5 else -1.0) * 0.4 * minf(t * 20.0, 1.0) * minf((2.4 - t) * 4.0, 1.0)
		1:  # airhorn ba-ba-baaa
			buf.resize(int(1.6 * SR))
			var ph := [0.0, 0.0, 0.0]
			var starts := [0.0, 0.22, 0.44]
			var lens := [0.15, 0.15, 1.1]
			for i in buf.size():
				var t := float(i) / SR
				var env := 0.0
				for k in 3:
					var tk: float = t - starts[k]
					if tk >= 0.0 and tk < lens[k]:
						env = minf(tk * 80.0, 1.0) * minf((lens[k] - tk) * 30.0, 1.0)
				var x := 0.0
				for v in 3:
					var f: float = 440.0 * [1.0, 1.26, 1.5][v] * (1.0 - 0.03 * minf(t, 1.0))
					ph[v] = fmod(ph[v] + f / SR, 1.0)
					x += ph[v] * 2.0 - 1.0
				buf[i] = tanh(x * 1.5) * 0.35 * env
		2:  # cris de foule
			buf.resize(int(2.2 * SR))
			var b1 := 0.0
			var b2 := 0.0
			var l1 := 0.0
			var l2 := 0.0
			for i in buf.size():
				var t := float(i) / SR
				var w := rng.randf_range(-1.0, 1.0)
				var f1 := 2.0 * sin(PI * (800.0 + 200.0 * sin(t * 3.0)) / SR)
				l1 += f1 * b1
				b1 += f1 * (w - l1 - 0.3 * b1)
				var f2 := 2.0 * sin(PI * 2400.0 / SR)
				l2 += f2 * b2
				b2 += f2 * (w - l2 - 0.4 * b2)
				var env := minf(t * 3.0, 1.0) * minf((2.2 - t) * 1.5, 1.0) * (0.8 + 0.2 * sin(t * 17.0))
				buf[i] = (b1 * 0.8 + b2 * 0.4) * env * 0.6
		3:  # laser
			buf.resize(int(0.5 * SR))
			var ph := 0.0
			for i in buf.size():
				var t := float(i) / SR
				var f := 2400.0 * exp(-t * 9.0) + 80.0
				ph += TAU * f / SR
				buf[i] = sin(ph + 2.0 * sin(ph * 0.5)) * exp(-t * 5.0) * 0.5
		4:  # impact
			buf.resize(int(2.0 * SR))
			var ph := 0.0
			var lp := 0.0
			for i in buf.size():
				var t := float(i) / SR
				ph += TAU * (40.0 + 120.0 * exp(-t * 20.0)) / SR
				var w := rng.randf_range(-1.0, 1.0)
				lp += (w - lp) * 0.08
				buf[i] = tanh(sin(ph) * exp(-t * 2.0) * 3.0) * 0.6 + lp * exp(-t * 3.0) * 0.8
	return to_wav(buf, false)


static func to_wav(buf: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var peak := 0.001
	for v in buf:
		peak = maxf(peak, absf(v))
	var g := 0.95 / peak
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i] * g, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = buf.size()
	return w
