class_name Analyzer
extends RefCounted
## Analyse d'un morceau : forme d'onde (100 points/s), BPM, premier temps, drops.

const HOP_S := 0.01
const SPEED := 12.0


static func analyze(stream: AudioStream, want_bpm: bool) -> Dictionary:
	var length := stream.get_length()
	var pb := stream.instantiate_playback()
	if pb == null or length <= 0.0:
		return {}
	var mix_rate := AudioServer.get_mix_rate()
	var eff := mix_rate / SPEED  # echantillons decodes par seconde de morceau
	var need := int(length * eff)
	var hop := maxi(int(eff * HOP_S), 1)
	var bass := PackedFloat32Array()
	var full := PackedFloat32Array()
	pb.start(0.0)
	var lp := 0.0
	var a := 1.0 - exp(-TAU * 150.0 / eff)
	var acc_b := 0.0
	var acc_f := 0.0
	var cnt := 0
	var got := 0
	while got < need and pb.is_playing():
		var chunk := pb.mix_audio(SPEED, mini(4096, need - got))
		if chunk.is_empty():
			break
		for v in chunk:
			var x := (v.x + v.y) * 0.5
			lp += (x - lp) * a
			acc_b += absf(lp)
			acc_f = maxf(acc_f, absf(x))
			cnt += 1
			if cnt >= hop:
				bass.append(acc_b / cnt)
				full.append(acc_f)
				acc_b = 0.0
				acc_f = 0.0
				cnt = 0
		got += chunk.size()
	pb.stop()
	# Normalisation
	var mb := 0.0001
	var mf := 0.0001
	for v in bass: mb = maxf(mb, v)
	for v in full: mf = maxf(mf, v)
	for i in bass.size():
		bass[i] /= mb
		full[i] /= mf
	var hop_s := hop / eff
	var res := {"bass": bass, "full": full, "bpm": 0.0, "offset": 0.0, "hop": hop_s}
	if want_bpm:
		res.bpm = _bpm(bass, hop_s)
	return res


static func _bpm(env: PackedFloat32Array, hop_s: float) -> float:
	var n := mini(env.size(), int(90.0 / hop_s))
	if n < 400:
		return 0.0
	var on := PackedFloat32Array()
	on.resize(n)
	for i in range(1, n):
		on[i] = maxf(env[i] - env[i - 1], 0.0)
	var best := 0.0
	var best_s := -1.0
	var bpm := 120.0
	while bpm <= 195.0:
		var s := _score(on, 60.0 / bpm / hop_s)
		if s > best_s:
			best_s = s
			best = bpm
		bpm += 0.5
	# affinage au dixieme
	var fine := best
	var b2 := best - 0.5
	while b2 <= best + 0.5:
		var s := _score(on, 60.0 / b2 / hop_s)
		if s > best_s:
			best_s = s
			fine = b2
		b2 += 0.1
	return snappedf(fine, 0.1)


static func _score(on: PackedFloat32Array, lag: float) -> float:
	var s := 0.0
	var n := on.size()
	for mult in [1.0, 2.0, 4.0]:
		var l: float = lag * mult
		var li := int(l)
		var fr := l - li
		var w: float = 1.0 / mult
		for i in range(0, n - li - 1, 2):
			s += on[i] * (on[i + li] * (1.0 - fr) + on[i + li + 1] * fr) * w
	return s


static func find_offset(env: PackedFloat32Array, bpm: float, hop_s := HOP_S) -> float:
	if bpm <= 0.0 or env.size() < 200:
		return 0.0
	var period := 60.0 / bpm / hop_s
	var best := 0.0
	var best_s := -1.0
	var n := mini(env.size(), int(60.0 / hop_s))
	for ph in int(period):
		var s := 0.0
		var k := float(ph)
		while k < n - 2:
			var i := int(k)
			s += maxf(env[i + 1] - env[i], 0.0) + maxf(env[i + 2] - env[i + 1], 0.0)
			k += period
		if s > best_s:
			best_s = s
			best = ph
	return (best + 1.5) * hop_s
