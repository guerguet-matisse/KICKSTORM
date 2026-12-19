class_name Deck
extends Node
## Une platine : lecteur, bus (EQ, filtres, FX, analyseur), hot cues, boucles, roll, casque.

const FX_NAMES := {3: "REV", 4: "ECHO", 5: "FLANGER", 6: "CRUSH"}

var idx := 0
var bus := 0
var player := AudioStreamPlayer.new()
var track: Dictionary = {}
var pitch := 1.0
var cue_pos := 0.0
var eq := {"low": 0.0, "mid": 0.0, "high": 0.0}
var filter := 0.0
var fader := 0.8
var xf_gain := 1.0
var taps: Array[float] = []
var hot_cues := [-1.0, -1.0, -1.0, -1.0]
var loop_on := false
var loop_a := 0.0
var loop_b := 0.0
var loop_beats := 0.0
var rolling := false
var slip_pos := 0.0
var slip_t := 0.0
var headphone := false
var cue_level := 0.6
var broken := false

var _eq: AudioEffectEQ6
var _lp: AudioEffectLowPassFilter
var _hp: AudioEffectHighPassFilter
var _spec: AudioEffectSpectrumAnalyzerInstance


func setup(i: int) -> void:
	idx = i
	var bname := "Deck%s" % ["A", "B"][i]
	bus = AudioServer.get_bus_index(bname)
	if bus == -1:
		bus = AudioServer.bus_count
		AudioServer.add_bus(bus)
		AudioServer.set_bus_name(bus, bname)
		AudioServer.set_bus_send(bus, "Master")
		var rv := AudioEffectReverb.new()
		rv.room_size = 0.85
		rv.wet = 0.35
		var dl := AudioEffectDelay.new()
		dl.tap1_delay_ms = 300.0
		dl.feedback_active = true
		dl.feedback_level_db = -8.0
		var ph := AudioEffectPhaser.new()
		ph.rate_hz = 0.4
		ph.depth = 1.0
		ph.feedback = 0.7
		var cr := AudioEffectDistortion.new()
		cr.mode = AudioEffectDistortion.MODE_LOFI
		cr.drive = 0.6
		cr.post_gain = -4.0
		var sp := AudioEffectSpectrumAnalyzer.new()
		sp.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
		var effects := [AudioEffectEQ6.new(), AudioEffectLowPassFilter.new(), AudioEffectHighPassFilter.new(), rv, dl, ph, cr, sp]
		for k in effects.size():
			AudioServer.add_bus_effect(bus, effects[k], k)
	_eq = AudioServer.get_bus_effect(bus, 0)
	_lp = AudioServer.get_bus_effect(bus, 1)
	_hp = AudioServer.get_bus_effect(bus, 2)
	_spec = AudioServer.get_bus_effect_instance(bus, 7) as AudioEffectSpectrumAnalyzerInstance
	for s in FX_NAMES:
		AudioServer.set_bus_effect_enabled(bus, s, false)
	player.bus = bname
	add_child(player)
	set_filter(0.0)
	for k in eq:
		set_eq(k, 0.0)


func has_track() -> bool:
	return not track.is_empty()


func is_playing() -> bool:
	return player.playing and not player.stream_paused


func load_track(t: Dictionary) -> void:
	player.stop()
	track = t
	player.stream = t.stream
	cue_pos = 0.0
	hot_cues = [-1.0, -1.0, -1.0, -1.0]
	loop_on = false
	rolling = false
	taps.clear()


func toggle_play() -> void:
	if not has_track() or broken:
		return
	if player.playing:
		player.stream_paused = not player.stream_paused
	else:
		player.stream_paused = false
		player.play(cue_pos)
	player.pitch_scale = pitch


func cue() -> void:
	if not has_track():
		return
	if is_playing():
		player.stop()
		player.stream_paused = false
		loop_on = false
	else:
		cue_pos = position()


func seek(pos: float) -> void:
	pos = clampf(pos, 0.0, length() - 0.05)
	if player.playing:
		player.seek(pos)
	else:
		cue_pos = pos


func position() -> float:
	if not player.playing:
		return cue_pos
	return player.get_playback_position()


func length() -> float:
	if not has_track():
		return 1.0
	return maxf(player.stream.get_length(), 1.0)


func base_bpm() -> float:
	return track.get("bpm", 150.0)


func offset() -> float:
	return track.get("offset", 0.0)


func bpm() -> float:
	return base_bpm() * pitch


func spb() -> float:
	return 60.0 / base_bpm()


func beat_pos() -> float:
	return (position() - offset()) / spb()


func phase() -> float:
	return fposmod(beat_pos(), 1.0)


func set_pitch(p: float) -> void:
	pitch = clampf(p, 0.75, 1.35)
	player.pitch_scale = pitch


func nudge(dir: float) -> void:
	if is_playing():
		player.seek(maxf(position() + dir * 0.015, 0.0))


func sync_to(other: Deck) -> void:
	if not has_track() or not other.has_track():
		return
	set_pitch(other.bpm() / base_bpm())
	if is_playing() and other.is_playing():
		var b := beat_pos()
		var target := floorf(b) + other.phase()
		if target - b > 0.5:
			target -= 1.0
		elif b - target > 0.5:
			target += 1.0
		player.seek(maxf(offset() + target * spb(), 0.0))


func tap() -> float:
	var now := Time.get_ticks_msec() / 1000.0
	if taps.size() > 0 and now - taps[-1] > 2.0:
		taps.clear()
	taps.append(now)
	if taps.size() > 8:
		taps.pop_front()
	if taps.size() >= 4:
		return 60.0 / ((taps[-1] - taps[0]) / (taps.size() - 1)) / pitch
	return 0.0


# ---------- Hot cues / boucles / roll ----------

func quantize(pos: float) -> float:
	var b := roundf((pos - offset()) / spb())
	return maxf(offset() + b * spb(), 0.0)


func hot_cue(i: int, erase := false) -> void:
	if not has_track():
		return
	if erase:
		hot_cues[i] = -1.0
	elif hot_cues[i] < 0.0:
		hot_cues[i] = quantize(position())
	else:
		loop_on = false
		seek(hot_cues[i])
		if not player.playing:
			toggle_play()


func toggle_loop(beats: float) -> void:
	if not has_track():
		return
	if loop_on and is_equal_approx(loop_beats, beats):
		loop_on = false
		return
	loop_beats = beats
	var start := floorf(beat_pos() / beats) * beats if beats >= 1.0 else floorf(beat_pos() * 4.0) / 4.0
	loop_a = maxf(offset() + start * spb(), 0.0)
	loop_b = loop_a + beats * spb()
	loop_on = true


func start_roll(beats: float) -> void:
	if not is_playing() or rolling:
		return
	rolling = true
	slip_pos = position()
	slip_t = Time.get_ticks_msec() / 1000.0
	loop_beats = beats
	loop_a = maxf(offset() + floorf(beat_pos() / beats) * beats * spb(), 0.0)
	loop_b = loop_a + beats * spb()
	loop_on = true


func end_roll() -> void:
	if not rolling:
		return
	rolling = false
	loop_on = false
	var el := Time.get_ticks_msec() / 1000.0 - slip_t
	if player.playing:
		player.seek(slip_pos + el * pitch)


# ---------- Mixer ----------

func set_eq(band: String, db: float) -> void:
	eq[band] = db
	var g := -60.0 if db <= -25.0 else db
	var b0: int = {"low": 0, "mid": 2, "high": 4}[band]
	_eq.set_band_gain_db(b0, g)
	_eq.set_band_gain_db(b0 + 1, g)


func set_filter(v: float) -> void:
	filter = clampf(v, -1.0, 1.0)
	_lp.cutoff_hz = 20000.0 * pow(0.01, -filter) if filter < -0.02 else 20000.0
	_hp.cutoff_hz = 10.0 * pow(400.0, filter) if filter > 0.02 else 10.0


func set_fx(slot: int, on: bool) -> void:
	AudioServer.set_bus_effect_enabled(bus, slot, on)


func fx_on(slot: int) -> bool:
	return AudioServer.is_bus_effect_enabled(bus, slot)


func public_gain() -> float:
	return fader * xf_gain


## Volume entendu par le public
func output() -> float:
	return public_gain() if is_playing() else 0.0


## Basses envoyees au public (apres EQ/filtre/FX)
func public_bass() -> float:
	if not is_playing() or _spec == null:
		return 0.0
	return _spec.get_magnitude_for_frequency_range(20, 160).length() * public_gain()


func _process(_d: float) -> void:
	var g := public_gain()
	if headphone:
		g = maxf(g, cue_level)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(g, 0.0001)))
	if loop_on and player.playing and not player.stream_paused:
		var p := player.get_playback_position()
		if p >= loop_b or p < loop_a - 0.05:
			player.seek(loop_a + fposmod(p - loop_a, loop_b - loop_a))
