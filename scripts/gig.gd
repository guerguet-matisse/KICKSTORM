class_name Gig
extends Node
## Un set : platines, mixer, pads, club 3D, energie de la foule, drops, demandes, tutoriel.

signal finished(result: Dictionary)

var venue: Dictionary
var mode := "career"  # career | free | tutorial
var ctx: Dictionary = {}
var rival_energy := 50.0
var rival_sum := 0.0
var bar_rival := ProgressBar.new()
var lbl_rival := Label.new()
var sing_cd := 0.0
var track_order: Array = []
# Incidents et invite
var incident_at := -1.0
var incident_type := ""
# Rappel (encore) en fin de set
var encore_state := ""  # "", "ask", "on", "done"
var encore_t := 0.0
var encore_sum := 0.0
var encore_len := 0.0
# Evenements : orage, invasion de scene, police
var storm_t := 0.0
var storm_drop := false
var invasion_t := 0.0
var police_t := 0.0
var power_off := false
var power_t := 0.0
var resume_play := [false, false]
var broken_t := 0.0
var guest_at := -1.0
var guest_t := 0.0
var guest_on := false
var guest_name := ""
# B2B joue a deux : le partenaire et toi enchainez les morceaux a tour de role
var b2b_on := false
var b2b_skill := 70.0
var b2b_turn := "player"
var b2b_mixing := false
var b2b_src := 0
var b2b_dst := 1
var b2b_wait := 0.0
var b2b_t := 0.0
var b2b_last_dom := -1
var b2b_shown := false
var b2b_names: Array = []
var b2b_idx := 0
# Set marathon (6 a 8 h comprimees) : fatigue en direct
var marathon := false
var moment := ""
var secret := false
var revealed := false
var m_fat := 0.0
var water_cd := 0.0
var club := Club.new()
var decks: Array[Deck] = []
var xfader := 0.5
var pad_players: Array[AudioStreamPlayer] = []
var cheer := AudioStreamPlayer.new()
var crowd_audio := CrowdAudio.new()
var wreck_run := 0.0

var energy := 30.0
var peak := 30.0
var energy_sum := 0.0
var elapsed := 0.0
var started := false
var ended := false
var transitions := 0
var combo := 0
var wreck_time := 0.0
var dominant := -1
var overlap_clean := 0.0
var msg_time := 0.0
var toast_time := 0.0
var new_achievements: Array[String] = []

# Drops
var bass_fast := 0.0
var bass_ref := 0.0
var quiet_time := 0.0
var drop_cd := 0.0
var drops := 0
var buildup := false

# Pads
var pad_cd := [0.0, 0.0, 0.0, 0.0, 0.0]
var pad_times: Array[float] = []
var pads_used := 0

# Tutoriel
var tuto_step := 0
var tuto_done := false

# UI
var ui := Control.new()
var lbl_time := Label.new()
var lbl_money := Label.new()
var lbl_combo := Label.new()
var lbl_msg := Label.new()
var lbl_sync := Label.new()
var lbl_cam := Label.new()
var lbl_toast := Label.new()
var bar_energy := ProgressBar.new()
var energy_fill := StyleBoxFlat.new()
var tuto_panel := PanelContainer.new()
var lbl_tuto := Label.new()
var help := PanelContainer.new()
var pause_panel := PanelContainer.new()
var dw: Array = [{}, {}]
var xf_slider := HSlider.new()

const KEYS := [
	{"play": KEY_A, "cue": KEY_Z, "sync": KEY_E, "tap": KEY_R, "kill": KEY_Q, "nl": KEY_S, "nr": KEY_D, "roll": KEY_T, "phones": KEY_G},
	{"play": KEY_U, "cue": KEY_I, "sync": KEY_O, "tap": KEY_P, "kill": KEY_J, "nl": KEY_K, "nr": KEY_L, "roll": KEY_M, "phones": KEY_H},
]
const HOT_KEYS := [[KEY_1, KEY_2, KEY_3, KEY_4], [KEY_7, KEY_8, KEY_9, KEY_0]]
const LOOP_KEYS := [[KEY_F1, KEY_F2, KEY_F3, KEY_F4], [KEY_F5, KEY_F6, KEY_F7, KEY_F8]]
const LOOP_SIZES := [1.0, 2.0, 4.0, 8.0]
const PAD_KEYS := [KEY_W, KEY_X, KEY_C, KEY_B, KEY_N]

const TUTO := [
	"Choisis un morceau dans la liste de la DECK A.",
	"Appuie sur PLAY de la deck A (touche A).",
	"Mets le crossfader à gauche (flèche gauche) : seule la deck A passe au public.",
	"Charge un autre morceau sur la DECK B.",
	"Active le CASQUE de la deck B (touche H) : tu l'entends, le public non.",
	"Lance la deck B (touche U).",
	"Appuie sur SYNC de la deck B (touche O) pour la caler sur la deck A.",
	"Coupe les basses de la deck B (touche J).",
	"Ramène le crossfader au centre (flèche bas).",
	"Échange les basses : coupe celles de A (Q) et rends celles de B (J).",
	"Crossfader à droite (flèche droite) : ta transition est finie !",
	"Fais un DROP : monte le FILTRE de la deck B 3 secondes puis remets-le au centre.",
]


func setup(v: Dictionary, m: String, context := {}) -> void:
	venue = v
	mode = m
	ctx = context
	if ctx.get("booking", {}).get("marathon", false):
		venue = v.duplicate()
		venue.len = 1500.0
		marathon = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	club.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(club)
	club.build(venue)
	if not ctx.is_empty():
		club.set_weather(ctx.weather)
	for i in 2:
		var d := Deck.new()
		d.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(d)
		d.setup(i)
		decks.append(d)
	for i in Game.pads.size():
		var p := AudioStreamPlayer.new()
		p.stream = Game.pads[i]
		p.volume_db = -4.0
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p)
		pad_players.append(p)
	add_child(crowd_audio)
	if Game.pads.size() > 2:
		cheer.stream = Game.pads[2]
		cheer.volume_db = -12.0
		cheer.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(cheer)
	Game.achievement.connect(_on_achievement)
	if ctx.get("prep", "") == "warm":
		energy = 42.0
	var door: String = ctx.get("booking", {}).get("door_prep", "")
	if door == "late":
		energy = 15.0
	elif door == "warm":
		energy = 42.0
	moment = ctx.get("booking", {}).get("moment", "")
	secret = ctx.get("booking", {}).get("secret", false)
	club.crowd.pit_started.connect(func(kind):
		if kind == "wall":
			_msg("WALL OF DEATH ! La foule s'écarte en deux... prépare le drop !", 3.5)
		else:
			energy += 4.0
			_msg("CIRCLE PIT ! (+4)", 2.5))
	if not ctx.is_empty():
		var inc_chance := 0.22 if Career.has_team("sound") else 0.35
		if ctx.get("booking", {}).get("sabotage", false):
			inc_chance = 1.0
		if randf() < inc_chance + 0.15:
			incident_at = venue.len * randf_range(0.3, 0.75)
			var types := ["power", "deck", "invasion"]
			if venue.outdoor:
				types += ["storm", "storm"]
			elif venue.far <= 1000:
				types += ["police", "police"]
			incident_type = types[randi() % types.size()]
		if ctx.get("b2b_group", []).size() > 0:
			b2b_on = true
			for x in ctx.b2b_group:
				b2b_names.append(x.name)
			guest_name = b2b_names[0]
			b2b_skill = float(ctx.b2b_group[0].get("skill", 75.0))
		elif not ctx.get("b2b", {}).is_empty():
			b2b_on = true
			guest_name = ctx.b2b.name
			b2b_skill = float(ctx.b2b.get("skill", 70.0))
		elif not is_battle() and randf() < 0.3:
			guest_at = venue.len * randf_range(0.25, 0.5)
			var rv: Dictionary = Game.cr.rivals[randi() % Game.cr.rivals.size()]
			guest_name = rv.name
	_build_ui()
	_set_xfader(0.5)
	if mode == "tutorial":
		_set_xfader(0.5)
		tuto_panel.visible = true
	else:
		if moment == "last_night":
			_msg("La dernière nuit du Printworks. Fais-la entrer dans l'histoire.", 6.0)
		elif moment == "homecoming":
			_msg("Ta famille est au premier rang. Ne les déçois pas !", 5.0)
		elif moment == "sunrise":
			_msg("Closing au lever du soleil : regarde le ciel changer pendant ton set.", 5.0)
		elif secret:
			_msg("SET SECRET : tu es annoncé comme « Invité surprise ». Fais-toi reconnaître (ton morceau, ou 2 drops) !", 6.0)
		elif moment == "idol":
			_msg("B2B avec ton idole %s. C'est le moment de ta vie." % ctx.get("b2b", {}).get("name", ""), 5.0)
		elif is_battle():
			_msg("BATTLE contre %s : fais mieux que sa barre rouge !" % ctx.battle.name, 5.0)
		elif not ctx.is_empty() and ctx.weather != "":
			_msg("Météo : %s. Charge un morceau et appuie sur PLAY" % ctx.weather, 5.0)
		else:
			_msg("Charge un morceau et appuie sur PLAY (Tab = aide)", 5.0)


func _exit_tree() -> void:
	if Game.achievement.is_connected(_on_achievement):
		Game.achievement.disconnect(_on_achievement)


# =====================================================================
# Boucle
# =====================================================================

func _process(delta: float) -> void:
	if ended:
		return
	var outs := [decks[0].output(), decks[1].output()]
	var any: bool = outs[0] + outs[1] > 0.05
	if any and not started:
		started = true
	var paused := get_tree().paused
	if started and not paused:
		_score(delta, outs)
	if mode == "tutorial" and not paused:
		_tutorial()
	for i in 5:
		pad_cd[i] = maxf(pad_cd[i] - delta, 0.0)

	var dom: int = 0 if outs[0] >= outs[1] else 1
	var beat: float = decks[dom].phase() if any else 0.0
	var ratio: float = 1.0 if energy > 25.0 else 0.35 + energy / 40.0
	var st := {
		"energy": energy, "beat": beat, "bass": clampf(bass_fast * 3.0, 0.0, 1.5), "playing": any,
		"ratio": ratio, "buildup": buildup, "silence": started and not any, "xf": xfader, "decks": [],
	}
	for d in decks:
		st.decks.append({"playing": d.is_playing(), "loaded": d.has_track(), "fader": d.fader, "eq": d.eq, "out": d.output(), "pitch": d.pitch})
	if moment == "sunrise":
		club.sunrise(clampf(elapsed / maxf(venue.len, 1.0), 0.0, 1.0))
	club.update(delta, st)
	wreck_run = maxf(wreck_run - delta, 0.0)
	if crowd_audio.is_inside_tree():
		crowd_audio.update(delta, energy, any and not get_tree().paused, beat, buildup, wreck_run > 2.0, int(venue.crowd + venue.far))
	_update_ui(delta)


func _incidents(delta: float) -> void:
	if incident_at >= 0.0 and elapsed >= incident_at:
		incident_at = -1.0
		if incident_type == "storm":
			storm_t = 30.0
			storm_drop = false
			club.set_weather("pluie")
			club.storm = 30.0
			energy -= 4.0
			_msg("ORAGE SUR LE FESTIVAL ! Garde le public : envoie un drop sous la pluie !", 5.0)
		elif incident_type == "invasion":
			invasion_t = 5.0
			_msg("UN FAN MONTE SUR SCÈNE ! Appuie sur ESPACE pour appeler la sécurité !", 5.0)
		elif incident_type == "police":
			police_t = 30.0
			AudioServer.set_bus_volume_db(0, -10.0)
			_msg("LA POLICE EXIGE DE BAISSER LE SON ! Appuie sur ESPACE pour négocier", 5.0)
		elif incident_type == "power":
			power_off = true
			power_t = 0.0
			for i in 2:
				resume_play[i] = decks[i].is_playing()
				if resume_play[i]:
					decks[i].player.stream_paused = true
			club.set_power(false)
			_msg("COUPURE DE COURANT ! Appuie vite sur ESPACE pour lancer le groupe électrogène !", 30.0)
		else:
			var i := 0 if decks[0].output() >= decks[1].output() else 1
			if decks[i].is_playing():
				decks[i].player.stream_paused = true
				decks[i].broken = true
				broken_t = 20.0
				_msg("PANNE DE LA PLATINE %s ! Passe vite sur l'autre platine !" % ["A", "B"][i], 4.0)
	if power_off:
		power_t += delta
	if storm_t > 0.0:
		storm_t -= delta
		energy -= delta * (0.0 if storm_drop else 0.35)
		if storm_t <= 0.0:
			_msg("L'orage est passé." + (" La foule a dansé sous la pluie !" if storm_drop else ""), 3.0)
	if invasion_t > 0.0:
		invasion_t -= delta
		if invasion_t <= 0.0:
			var i := 0 if decks[0].output() >= decks[1].output() else 1
			if decks[i].is_playing():
				decks[i].player.seek(decks[i].player.get_playback_position() + randf_range(0.3, 1.2))
			energy -= 8.0
			_msg("Le fan a bousculé la platine %s ! Recale vite le morceau" % ["A", "B"][i], 3.5)
	if police_t > 0.0:
		police_t -= delta
		energy -= delta * 0.25
		if police_t <= 0.0:
			AudioServer.set_bus_volume_db(0, 0.0)
			_msg("La police est partie : le son remonte !", 2.5)
	if broken_t > 0.0:
		broken_t -= delta
		if broken_t <= 0.0:
			for d in decks:
				if d.broken:
					d.broken = false
					_msg("La platine est réparée.", 2.0)
	if b2b_on:
		_b2b(delta)
	# Invite surprise (b2b)
	if guest_at >= 0.0 and elapsed >= guest_at and not guest_on:
		guest_at = -1.0
		guest_on = true
		guest_t = 0.0
		club.show_guest(true, hash(guest_name))
		energy += 6.0
		_msg("INVITÉ SURPRISE : %s monte sur scène pour un b2b ! Il prend la platine B." % guest_name, 4.0)
	if guest_on:
		guest_t += delta
		_guest_ai(delta)
		if guest_t > 75.0:
			guest_on = false
			club.show_guest(false)
			Game.cr.fans += 150
			_msg("%s quitte la scène sous les applaudissements (+150 fans)" % guest_name, 3.0)


func _reveal() -> void:
	revealed = true
	energy += 25.0
	club.on_drop(1.0)
	crowd_audio.drop(1.0)
	_msg("LA FOULE T'A RECONNU : L'INVITÉ SURPRISE, C'EST %s !!!" % Game.dj_name.to_upper(), 5.0)


func _guest_ai(delta: float) -> void:
	_mix_ai(delta, 0, 1, guest_t)


func _b2b(delta: float) -> void:
	if not b2b_shown:
		b2b_shown = true
		club.show_guest(true, hash(guest_name))
		if b2b_names.size() > 0:
			_msg("CLOSING B2B à %d : toi, %s. Chacun son tour ! Lance le premier morceau." % [b2b_names.size() + 1, ", ".join(b2b_names)], 6.0)
		else:
			_msg("B2B avec %s : vous enchaînez les morceaux à tour de rôle. Lance le premier !" % guest_name, 5.0)
	var o0 := decks[0].output()
	var o1 := decks[1].output()
	if o0 + o1 < 0.05:
		return
	var dom := 0 if o0 >= o1 else 1
	if b2b_mixing:
		b2b_t += delta
		_mix_ai(delta, b2b_src, b2b_dst, b2b_t)
		energy = minf(energy + delta * b2b_skill / 100.0 * 0.6, 100.0)
		if b2b_t > 31.0:
			b2b_mixing = false
			b2b_turn = "player"
			b2b_last_dom = b2b_dst
			_msg("À toi ! Enchaîne le prochain morceau sur la platine %s" % ["A", "B"][1 - b2b_dst], 4.0)
		return
	if b2b_last_dom < 0:
		b2b_last_dom = dom
		b2b_wait = randf_range(45.0, 70.0)
		b2b_turn = "partner"
		return
	if dom != b2b_last_dom and b2b_turn == "player" and decks[dom].output() > 0.25:
		b2b_last_dom = dom
		b2b_turn = "partner"
		b2b_wait = randf_range(45.0, 80.0)
		_msg("Bien joué ! %s prépare la suite..." % guest_name, 3.0)
	if b2b_turn == "partner":
		b2b_wait -= delta
		if b2b_wait <= 0.0:
			if b2b_names.size() > 0:
				guest_name = b2b_names[b2b_idx % b2b_names.size()]
				b2b_idx += 1
				club.show_guest(true, hash(guest_name))
				b2b_skill = float(Career.rival_by_name(guest_name).get("skill", 75.0))
			b2b_mixing = true
			b2b_t = 0.0
			b2b_src = dom
			b2b_dst = 1 - dom
			_msg("%s mixe sur la platine %s" % [guest_name, ["A", "B"][b2b_dst]], 3.0)


## IA de mix : charge un morceau sur dst, le cale sur src, echange les basses puis le crossfader
func _mix_ai(delta: float, src: int, dst: int, tt: float) -> void:
	var b := decks[dst]
	var a := decks[src]
	var to: float = 1.0 if dst == 1 else 0.0
	if tt < 1.0:
		return
	if not b.has_track() or (not b.is_playing() and tt < 4.0) or (tt < 1.2 and b.track == a.track):
		var pool := Game.tracks.filter(func(t): return t.known and t != a.track)
		if pool.is_empty():
			return
		if b.is_playing():
			b.toggle_play()
		b.load_track(pool[randi() % pool.size()])
		b.set_eq("low", -26.0)
		dw[dst].low.set_value_no_signal(-26.0)
		b.fader = 0.8
		dw[dst].vol.set_value_no_signal(0.8)
		b.toggle_play()
		if a.has_track():
			b.sync_to(a)
			dw[dst].pitch.set_value_no_signal(b.pitch)
	elif tt > 3.0 and tt < 3.2 and a.has_track() and b.is_playing():
		b.sync_to(a)
	elif tt > 10.0 and tt < 18.0:
		_set_xfader(move_toward(xfader, 0.5, delta * 0.12))
	elif tt > 18.0 and tt < 19.0 and b.eq.low < -20.0:
		a.set_eq("low", -26.0)
		dw[src].low.set_value_no_signal(-26.0)
		b.set_eq("low", 0.0)
		dw[dst].low.set_value_no_signal(0.0)
	elif tt > 20.0 and tt < 30.0:
		_set_xfader(move_toward(xfader, to, delta * 0.08))
	elif tt > 30.0 and tt < 30.2 and a.is_playing():
		a.toggle_play()
		a.set_eq("low", 0.0)
		dw[src].low.set_value_no_signal(0.0)


func _score(delta: float, outs: Array) -> void:
	elapsed += delta
	if not ctx.is_empty():
		_incidents(delta)
	var total: float = outs[0] + outs[1]
	var both: bool = outs[0] > 0.25 and outs[1] > 0.25
	var dom: int = 0 if outs[0] >= outs[1] else 1
	var mult := Game.energy_mult()
	if not ctx.is_empty():
		mult *= Career.gig_mult(ctx)
		if secret and not revealed:
			mult *= 0.75
		var dtr: Dictionary = decks[dom].track
		if not dtr.is_empty():
			if dtr.get("lead", "") == ctx.taste:
				mult *= 1.2
			if not dtr.gen and Career.is_released(dtr.name):
				mult *= 1.25
				sing_cd -= delta
				if secret and not revealed and outs[dom] > 0.4:
					_reveal()
				if sing_cd <= 0.0 and outs[dom] > 0.3:
					sing_cd = 25.0
					_msg("La foule reconnaît ton morceau « %s » !" % dtr.name, 2.5)

	if total < 0.1:
		energy -= 12.0 * delta
		combo = 0
		if not power_off:
			_msg("SILENCE ! La foule décroche...", 0.5)
		dominant = -1
	elif both:
		var a := decks[0]
		var b := decks[1]
		var bpm_diff := absf(a.bpm() - b.bpm()) / b.bpm()
		var ph := absf(wrapf(a.phase() - b.phase(), -0.5, 0.5))
		var tol := 0.08 + 0.02 * Career.skill("ear") + (0.02 if ctx.get("prep", "") == "ear" else 0.0)
		if bpm_diff > 0.012 or ph > tol:
			energy -= 14.0 * delta
			wreck_time += delta
			wreck_run += delta * 2.0
			overlap_clean = 0.0
			combo = 0
			_msg("TRAINWRECK ! Synchronise les platines (SYNC)", 0.5)
		else:
			overlap_clean += delta
			energy += 2.5 * mult * delta
			if a.eq.low > -10.0 and b.eq.low > -10.0 and outs[0] > 0.5 and outs[1] > 0.5:
				energy -= 3.0 * delta
				_msg("Deux basses en même temps : coupe le LOW d'une platine", 0.5)
	else:
		energy += 4.0 * mult * delta

	# Transitions
	if total >= 0.1:
		if dominant != -1 and dom != dominant and decks[dominant].output() > 0.05:
			if overlap_clean > 1.5:
				combo += 1
				transitions += 1
				var bonus := (6.0 + combo * 2.0) * (1.0 + 0.25 * Career.skill("trans"))
				energy += bonus
				_msg("TRANSITION PROPRE ! x%d  (+%d)" % [combo, int(bonus)], 2.0)
				Game.unlock("transition")
				if combo >= 5:
					Game.unlock("combo5")
			overlap_clean = 0.0
		dominant = dom
		var dt: Dictionary = decks[dom].track
		if not dt.is_empty() and not dt.gen:
			Game.unlock("own_track")

	_detect_drop(delta, total)

	if is_battle():
		var rv: Dictionary = ctx.battle
		var target: float = rv.skill + sin(elapsed * 0.35) * 8.0 + sin(elapsed * 1.3) * 4.0
		rival_energy = lerpf(rival_energy, clampf(target, 0.0, 100.0), delta * 0.3)
		rival_sum += rival_energy * delta
	if secret and not revealed and Game.cr.get("mask_gigs", 0) >= 8 and int(Game.avatar.get("mask", 0)) > 0 and elapsed > 40.0:
		_reveal()
	if marathon:
		var fit: float = Career.health_score() / 100.0
		m_fat = minf(m_fat + delta * (0.075 - 0.03 * fit), 100.0)
		water_cd = maxf(water_cd - delta, 0.0)
		energy -= delta * m_fat / 100.0 * 0.6
	energy = clampf(energy, 0.0, 100.0)
	if energy >= 99.9:
		Game.unlock("full_energy")
	peak = maxf(peak, energy)
	energy_sum += energy * delta
	if encore_state == "on":
		encore_t += delta
		encore_sum += energy * delta
		if encore_t >= encore_len:
			encore_state = "done"
			_finish()
		return
	if encore_state == "ask":
		encore_t -= delta
		if encore_t <= 0.0:
			encore_state = "done"
			_finish()
		return
	if mode == "career" and elapsed >= venue.len:
		var avg_now := energy_sum / maxf(elapsed, 1.0)
		if not ctx.is_empty() and encore_state == "" and (avg_now >= 55.0 or (moment == "last_night" and avg_now >= 30.0)):
			encore_state = "ask"
			encore_t = 15.0
			club.crowd.drop()
			_msg("« ONE MORE ! ONE MORE ! » La foule réclame un RAPPEL : appuie sur ENTRÉE !", 15.0)
			return
		_finish()


## La foule detecte les drops : basses qui disparaissent (breakdown, LOW coupe, filtre)
## pendant au moins ~4 temps puis reviennent fort.
func _detect_drop(delta: float, total: float) -> void:
	drop_cd = maxf(drop_cd - delta, 0.0)
	var b := decks[0].public_bass() + decks[1].public_bass()
	bass_fast = lerpf(bass_fast, b, minf(delta * 12.0, 1.0))
	if total < 0.1:
		quiet_time = 0.0
		buildup = false
		return
	if bass_fast > bass_ref:
		bass_ref = lerpf(bass_ref, bass_fast, minf(delta * 2.0, 1.0))
	elif bass_fast > bass_ref * 0.5:
		bass_ref = lerpf(bass_ref, bass_fast, delta * 0.05)
	var spb := decks[dominant if dominant >= 0 else 0].spb() if decks[0].has_track() or decks[1].has_track() else 0.4
	if bass_ref > 0.0005 and bass_fast < bass_ref * 0.3:
		quiet_time += delta
	elif bass_fast > bass_ref * 0.65:
		if quiet_time >= spb * 3.5 and quiet_time < 90.0 and drop_cd <= 0.0:
			var power := clampf(quiet_time / (spb * 16.0), 0.25, 1.0)
			var bonus := (5.0 + 8.0 * power) * (1.0 + 0.2 * Career.skill("drops"))
			energy += bonus
			drops += 1
			if storm_t > 0.0 and not storm_drop:
				storm_drop = true
				energy += 10.0
				_msg("DROP SOUS L'ORAGE ! La foule devient folle (+10)", 3.0)
			drop_cd = 3.0
			club.on_drop(power)
			crowd_audio.drop(power)
			if club.crowd.pit_mode == "rush":
				energy += 8.0
				_msg("LES DEUX MURS SE RENTRENT DEDANS ! (+8)", 3.0)
			if secret and not revealed and drops >= 2:
				_reveal()
			_msg("DROP !!!  (+%d)" % int(bonus), 2.0)
			if drops >= 10:
				Game.unlock("drops10")
		quiet_time = 0.0
	buildup = quiet_time > spb * 2.0


func _tutorial() -> void:
	if tuto_done:
		return
	var a := decks[0]
	var b := decks[1]
	var ok := false
	match tuto_step:
		0: ok = a.has_track()
		1: ok = a.is_playing()
		2: ok = xfader < 0.3
		3: ok = b.has_track()
		4: ok = b.headphone
		5: ok = b.is_playing()
		6: ok = a.is_playing() and b.is_playing() and absf(wrapf(a.phase() - b.phase(), -0.5, 0.5)) < 0.08 and absf(a.bpm() - b.bpm()) < 0.5
		7: ok = b.eq.low <= -25.0
		8: ok = xfader > 0.4 and xfader < 0.6
		9: ok = a.eq.low <= -25.0 and b.eq.low > -10.0
		10: ok = xfader > 0.7
		11: ok = drops >= 1
	if ok:
		tuto_step += 1
		if tuto_step >= TUTO.size():
			tuto_done = true
			Game.unlock("tutorial")
			lbl_tuto.text = "TUTORIEL TERMINÉ !\nTu sais mixer. Échap > Terminer pour revenir au menu."
			_msg("BRAVO !", 3.0)
		else:
			_msg("Étape réussie !", 1.2)
	if not tuto_done:
		lbl_tuto.text = "TUTORIEL  %d / %d\n\n%s" % [tuto_step + 1, TUTO.size(), TUTO[tuto_step]]


func is_battle() -> bool:
	return not ctx.is_empty() and not ctx.get("battle", {}).is_empty()


func _finish() -> void:
	if ended:
		return
	ended = true
	for d in decks:
		d.player.stop()
	var avg := energy_sum / maxf(elapsed, 1.0)
	var res := {"venue": venue, "avg": avg, "peak": peak, "transitions": transitions, "wreck": wreck_time, "mode": mode,
		"pay": 0, "rep": 0, "drops": drops, "rank": -1, "achievements": new_achievements, "ctx": ctx,
		"battle_win": false, "rival_avg": 0.0, "marathon": marathon, "m_fat": m_fat, "revealed": revealed, "encore": (encore_sum / maxf(encore_t, 1.0)) if encore_t > 5.0 and encore_sum > 0.0 else -1.0}
	AudioServer.set_bus_volume_db(0, 0.0)
	if is_battle():
		res.rival_avg = rival_sum / maxf(elapsed, 1.0)
		res.battle_win = avg > res.rival_avg
	if mode == "career" and elapsed > 20.0:
		var pay := 0 if not ctx.is_empty() else int(venue.pay * clampf(avg / 60.0, 0.15, 1.8)) + transitions * 10
		var rep := int((avg - 35.0) / 4.5) + transitions / 2 - int(wreck_time / 5.0)
		if avg < 30.0:
			rep = -3
		res.pay = pay
		res.rep = rep
		Game.money += pay
		Game.total_earned += pay
		Game.reputation = maxi(0, Game.reputation + rep)
		Game.gigs_done += 1
		Game.best_energy = maxf(Game.best_energy, avg)
		res.rank = Game.add_score(venue.id, avg, pay)
		Game.unlock("first_set")
		if elapsed >= venue.len and wreck_time <= 0.0:
			Game.unlock("clean_set")
		if venue.id == "awakenings":
			Game.unlock("fest")
		if venue.id == "arena":
			Game.unlock("arena")
		if Game.total_earned >= 10000:
			Game.unlock("rich")
		Game.save_game()
	get_tree().paused = false
	finished.emit(res)


# =====================================================================
# Entrees
# =====================================================================

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			club.zoom(-1.0)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			club.zoom(1.0)
	if ev is InputEventMouseMotion:
		if ev.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			club.free_look(ev.relative, false)
		elif ev.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			club.free_look(ev.relative, true)
	if not (ev is InputEventKey):
		return
	var k: int = ev.keycode
	var pk: int = ev.physical_keycode
	# Relachement : fin du roll
	if not ev.pressed:
		for i in 2:
			if k == KEYS[i].roll:
				decks[i].end_roll()
		return
	if ev.echo and not k in [KEY_LEFT, KEY_RIGHT]:
		return
	if k == KEY_ESCAPE:
		_toggle_pause()
		return
	if get_tree().paused:
		return
	if k == KEY_SPACE and invasion_t > 0.0:
		invasion_t = 0.0
		energy += 3.0
		_msg("La sécurité raccompagne le fan, le public applaudit (+3)", 2.5)
		return
	if k == KEY_SPACE and police_t > 0.0:
		if randf() < 0.6:
			police_t = 0.0
			AudioServer.set_bus_volume_db(0, 0.0)
			_msg("Négociation réussie : le son reste fort !", 2.5)
		else:
			police_t = minf(police_t, 15.0)
			_msg("Ils ne veulent rien entendre... encore 15 s de son bas", 2.5)
		return
	if k == KEY_ENTER or k == KEY_KP_ENTER:
		if encore_state == "ask":
			encore_state = "on"
			encore_len = clampf(venue.len * 0.35, 60.0, 120.0)
			encore_t = 0.0
			energy += 8.0
			club.on_drop(1.0)
			_msg("RAPPEL ! Joue un dernier morceau énorme !", 3.5)
			return
	if k == KEY_Y and marathon:
		if water_cd <= 0.0:
			water_cd = 60.0
			m_fat = maxf(m_fat - 18.0, 0.0)
			_msg("Une pause eau + électrolytes : fatigue -18", 2.0)
		else:
			_msg("Tu as déjà bu il y a peu (%d s)" % int(water_cd), 1.5)
		return
	if k == KEY_SPACE and power_off:
		power_off = false
		club.set_power(true)
		for i in 2:
			if resume_play[i]:
				decks[i].player.stream_paused = false
		if power_t < 4.0:
			energy += 5.0
			_msg("Réaction éclair ! Le son revient (+5)", 2.0)
			Game.unlock("incident")
		else:
			_msg("Le son revient...", 2.0)
		return
	match k:
		KEY_V: _msg("Caméra : " + club.cycle_camera(), 1.5)
		KEY_TAB: help.visible = not help.visible
		KEY_LEFT: _set_xfader(xfader - 0.05)
		KEY_RIGHT: _set_xfader(xfader + 0.05)
		KEY_DOWN: _set_xfader(0.5)
	for p in PAD_KEYS.size():
		if k == PAD_KEYS[p]:
			_pad(p)
	for i in 2:
		var km: Dictionary = KEYS[i]
		var d := decks[i]
		for c in 4:
			if pk == HOT_KEYS[i][c]:
				_hot(i, c, ev.shift_pressed)
			if k == LOOP_KEYS[i][c]:
				_loop(i, LOOP_SIZES[c])
		if k == km.play: _play(i)
		elif k == km.cue: _cue(i)
		elif k == km.sync: _sync(i)
		elif k == km.tap: _tap(i)
		elif k == km.nl: d.nudge(-1)
		elif k == km.nr: d.nudge(1)
		elif k == km.roll: _roll(i, true)
		elif k == km.phones: _phones(i)
		elif k == km.kill:
			var v: float = 0.0 if d.eq.low <= -25.0 else -26.0
			d.set_eq("low", v)
			dw[i].low.set_value_no_signal(v)
			club.touch(1, "mixer")


func _toggle_pause() -> void:
	var p := not get_tree().paused
	get_tree().paused = p
	pause_panel.visible = p


func _play(i: int) -> void:
	decks[i].toggle_play()
	club.touch(i, "jog%d" % i)


func _cue(i: int) -> void:
	decks[i].cue()
	club.touch(i, "jog%d" % i)


func _sync(i: int) -> void:
	var o := decks[1 - i]
	if not o.has_track():
		_msg("Charge l'autre platine pour synchroniser", 1.5)
		return
	decks[i].sync_to(o)
	dw[i].pitch.set_value_no_signal(decks[i].pitch)
	club.touch(i, "jog%d" % i)


func _tap(i: int) -> void:
	var d := decks[i]
	if not d.has_track():
		return
	var b := d.tap()
	if b > 0.0:
		b = roundf(b * 2.0) / 2.0
		Game.set_track_bpm(d.track, b)
		_msg("Deck %s : BPM réglé à %.1f" % [["A", "B"][i], b], 1.5)
	else:
		_msg("TAP : tape en rythme (4 fois minimum)", 1.0)


func _hot(i: int, c: int, erase: bool) -> void:
	decks[i].hot_cue(c, erase)
	club.touch(i, "jog%d" % i)


func _loop(i: int, beats: float) -> void:
	decks[i].toggle_loop(beats)
	if decks[i].loop_on:
		Game.unlock("loop")
		_msg("Boucle %s temps (deck %s)" % [str(beats), ["A", "B"][i]], 1.0)
	club.touch(i, "jog%d" % i)


func _roll(i: int, on: bool) -> void:
	if on:
		decks[i].start_roll(0.25)
		club.touch(i, "jog%d" % i)
	else:
		decks[i].end_roll()


func _phones(i: int) -> void:
	decks[i].headphone = not decks[i].headphone
	dw[i].phones.button_pressed = decks[i].headphone


func _pad(p: int) -> void:
	if not Game.has_gear("sampler"):
		_msg("Achète le Sampler en boutique pour utiliser les pads", 1.5)
		return
	if p >= pad_players.size() or pad_cd[p] > 0.0:
		return
	pad_players[p].play()
	pad_cd[p] = 1.0
	pads_used += 1
	club.touch(1, "mixer")
	var now := Time.get_ticks_msec() / 1000.0
	pad_times.append(now)
	pad_times = pad_times.filter(func(x): return now - x < 6.0)
	if started:
		if pad_times.size() > 3:
			energy -= 2.0
			_msg("Calme-toi sur les pads !", 1.0)
		else:
			energy += 1.5
	if pads_used >= 20:
		Game.unlock("pads20")


func _set_xfader(v: float) -> void:
	xfader = clampf(v, 0.0, 1.0)
	decks[0].xf_gain = clampf(2.0 * (1.0 - xfader), 0.0, 1.0)
	decks[1].xf_gain = clampf(2.0 * xfader, 0.0, 1.0)
	xf_slider.set_value_no_signal(xfader)
	club.touch(1, "xf")


func _msg(text: String, dur: float) -> void:
	if lbl_msg.text == text and msg_time > 0.2:
		msg_time = maxf(msg_time, dur)
		return
	lbl_msg.text = text
	msg_time = dur


func _on_achievement(title: String) -> void:
	new_achievements.append(title)
	lbl_toast.text = "SUCCÈS DÉBLOQUÉ : " + title
	toast_time = 4.0


# =====================================================================
# Interface
# =====================================================================

func _btn(text: String, cb: Callable, parent: Node, w := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	if w > 0:
		b.custom_minimum_size.x = w
	parent.add_child(b)
	return b


func _small(b: Button) -> Button:
	b.add_theme_font_size_override("font_size", 12)
	return b


func _vslider(label: String, mn: float, mx: float, val: float, cb: Callable, parent: Node) -> VSlider:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)
	var s := VSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = 0.01
	s.value = val
	s.custom_minimum_size = Vector2(26, 82)
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(cb)
	s.tooltip_text = UITheme.tip(label)
	box.add_child(s)
	var l := Label.new()
	l.text = label
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 11)
	box.add_child(l)
	return s


func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.033, 0.042, minf(bg.a, 0.86))
	s.border_color = border
	s.set_border_width_all(0)
	s.border_width_top = 2
	s.set_corner_radius_all(3)
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 14
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	return s


func _center_panel(p: PanelContainer, col: Color) -> void:
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.add_theme_stylebox_override("panel", _panel_style(Color(0, 0, 0, 0.92), col))
	p.visible = false
	ui.add_child(p)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = UITheme.make(venue.color, 12)
	# console compacte : boutons plus serres
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var bsb := ui.theme.get_stylebox(st, "Button").duplicate() as StyleBoxFlat
		bsb.content_margin_left = 7
		bsb.content_margin_right = 7
		bsb.content_margin_top = 2
		bsb.content_margin_bottom = 2
		ui.theme.set_stylebox(st, "Button", bsb)
	ui.theme.set_font_size("font_size", "Button", 13)
	layer.add_child(ui)
	var col: Color = venue.color

	# Barre du haut
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.add_theme_stylebox_override("panel", _panel_style(Color(0, 0, 0, 0.7), col))
	ui.add_child(top)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	top.add_child(hb)
	var badge := UITheme.live_badge("LIVE" if mode == "career" else ("TUTO" if mode == "tutorial" else "FREE"))
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(badge)
	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", -5)
	hb.add_child(lvb)
	var lv := Label.new()
	lv.text = Game.dj_name.to_upper() + "  @  " + venue.name.to_upper()
	lv.add_theme_font_override("font", UITheme.font("bold"))
	lv.add_theme_font_size_override("font_size", 21)
	lvb.add_child(lv)
	var lsub := Label.new()
	lsub.text = Career.city(venue.city).name.to_upper() if venue.has("city") else ""
	if not ctx.is_empty():
		lsub.text = ctx.city.name.to_upper() + ("  ·  " + ctx.weather.to_upper() if ctx.weather != "" else "") + "  ·  GOÛT : " + Career.TASTE_NAMES[ctx.taste].to_upper() + "  ·  FATIGUE %d %%" % int(Game.cr.fatigue)
	lsub.add_theme_font_override("font", UITheme.font("cond"))
	lsub.add_theme_font_size_override("font_size", 13)
	lsub.add_theme_color_override("font_color", col)
	lvb.add_child(lsub)
	lbl_time.add_theme_font_override("font", UITheme.font("head"))
	lbl_time.add_theme_font_size_override("font_size", 26)
	hb.add_child(lbl_time)
	var el := Label.new()
	el.text = "ÉNERGIE"
	el.add_theme_font_override("font", UITheme.font("semi"))
	el.add_theme_font_size_override("font_size", 15)
	el.add_theme_color_override("font_color", UITheme.MUTED)
	hb.add_child(el)
	energy_fill.set_corner_radius_all(2)
	bar_energy.add_theme_stylebox_override("fill", energy_fill)
	bar_energy.custom_minimum_size = Vector2(320, 14)
	bar_energy.tooltip_text = UITheme.tip("ÉNERGIE")
	bar_energy.mouse_filter = Control.MOUSE_FILTER_STOP
	bar_energy.show_percentage = false
	bar_energy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(bar_energy)
	hb.add_child(lbl_combo)
	if is_battle():
		lbl_rival.text = ctx.battle.name
		lbl_rival.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
		hb.add_child(lbl_rival)
		bar_rival.custom_minimum_size = Vector2(200, 22)
		bar_rival.show_percentage = false
		bar_rival.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var rs := StyleBoxFlat.new()
		rs.bg_color = Color(1, 0.25, 0.25)
		bar_rival.add_theme_stylebox_override("fill", rs)
		hb.add_child(bar_rival)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(sp)
	lbl_cam.add_theme_font_size_override("font_size", 14)
	for l in [lbl_cam, lbl_money, lbl_combo]:
		l.add_theme_font_override("font", UITheme.font("semi"))
	lbl_combo.add_theme_font_size_override("font_size", 19)
	lbl_combo.add_theme_color_override("font_color", UITheme.GOLD)
	lbl_money.add_theme_font_size_override("font_size", 17)
	lbl_cam.add_theme_color_override("font_color", UITheme.MUTED)
	hb.add_child(lbl_cam)
	hb.add_child(lbl_money)

	lbl_msg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	lbl_msg.position.y = 52
	lbl_msg.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_msg.add_theme_font_size_override("font_size", 38)
	lbl_msg.add_theme_font_override("font", UITheme.font("head"))
	lbl_msg.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_msg.add_theme_constant_override("outline_size", 8)
	ui.add_child(lbl_msg)

	# Toast succes
	lbl_toast.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	lbl_toast.position = Vector2(-20, 50)
	lbl_toast.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lbl_toast.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
	lbl_toast.add_theme_font_size_override("font_size", 18)
	lbl_toast.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_toast.add_theme_constant_override("outline_size", 6)
	ui.add_child(lbl_toast)

	# Tutoriel
	tuto_panel.position = Vector2(16, 60)
	tuto_panel.custom_minimum_size.x = 420
	tuto_panel.add_theme_stylebox_override("panel", _panel_style(Color(0, 0, 0, 0.85), Color(0.3, 1, 0.5)))
	tuto_panel.visible = false
	ui.add_child(tuto_panel)
	lbl_tuto.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_tuto.add_theme_font_size_override("font_size", 17)
	tuto_panel.add_child(lbl_tuto)

	# Panneau du bas
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom.add_theme_stylebox_override("panel", _panel_style(Color(0.02, 0.02, 0.04, 0.88), col))
	ui.add_child(bottom)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bottom.add_child(row)
	_deck_panel(0, row)
	_mixer_panel(row)
	_deck_panel(1, row)

	_build_help()
	_build_pause()


func _deck_panel(i: int, parent: Node) -> void:
	var d := decks[i]
	var w: Dictionary = dw[i]
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_stretch_ratio = 1.0
	vb.custom_minimum_size.x = 380
	vb.add_theme_constant_override("separation", 3)
	parent.add_child(vb)
	var km: Dictionary = KEYS[i]
	var kn := func(k): return OS.get_keycode_string(k)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "DECK %s" % ["A", "B"][i]
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", venue.color)
	head.add_child(title)
	var ob := OptionButton.new()
	ob.focus_mode = Control.FOCUS_NONE
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.clip_text = true
	ob.custom_minimum_size.x = 120
	ob.add_theme_font_size_override("font_size", 12)
	ob.add_item("- Choisir un morceau -")
	if track_order.is_empty():
		var pl: Array = ctx.get("playlist", [])
		for n in pl:
			for t in Game.tracks:
				if t.name == n:
					track_order.append(t)
		for t in Game.tracks:
			if not t in track_order:
				track_order.append(t)
	var pl2: Array = ctx.get("playlist", [])
	for t in track_order:
		var tag := "[GEN %s] " % t.lead.to_upper() if t.gen and t.lead != "none" else ("[GEN] " if t.gen else "")
		var star := "* " if t.name in pl2 else ""
		ob.add_item(star + tag + t.name + "  (%s BPM)" % (str(t.bpm) if t.known else "?"))
	ob.item_selected.connect(func(idx):
		if idx > 0:
			d.load_track(track_order[idx - 1])
			d.set_pitch(1.0)
			w.pitch.set_value_no_signal(1.0))
	head.add_child(ob)
	w.phones = Button.new()
	w.phones.text = "CASQUE [%s]" % kn.call(km.phones)
	w.phones.add_theme_font_size_override("font_size", 12)
	w.phones.toggle_mode = true
	w.phones.focus_mode = Control.FOCUS_NONE
	w.phones.toggled.connect(func(on): d.headphone = on)
	head.add_child(w.phones)
	w.info = Label.new()
	w.info.add_theme_font_size_override("font_size", 12)
	w.info.clip_text = true
	vb.add_child(w.info)
	w.wave = Waveform.new()
	w.wave.deck = d
	w.wave.color = venue.color
	vb.add_child(w.wave)
	var hb := HBoxContainer.new()
	vb.add_child(hb)
	w.play = _small(_btn("PLAY [%s]" % kn.call(km.play), _play.bind(i), hb, 84))
	_small(_btn("CUE [%s]" % kn.call(km.cue), _cue.bind(i), hb))
	_small(_btn("SYNC [%s]" % kn.call(km.sync), _sync.bind(i), hb))
	_small(_btn("TAP [%s]" % kn.call(km.tap), _tap.bind(i), hb))
	_small(_btn("<", d.nudge.bind(-1.0), hb))
	_small(_btn(">", d.nudge.bind(1.0), hb))
	w.beats = Label.new()
	hb.add_child(w.beats)
	var hc := HBoxContainer.new()
	hc.add_theme_constant_override("separation", 2)
	vb.add_child(hc)
	var lh := Label.new()
	lh.text = "HOT"
	lh.add_theme_font_size_override("font_size", 11)
	hc.add_child(lh)
	var hk: Array = ["1", "2", "3", "4"] if i == 0 else ["7", "8", "9", "0"]
	w.hot = []
	for c in 4:
		var b := _small(_btn(" %d " % (c + 1), _hot.bind(i, c, false), hc))
		b.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
				_hot(i, c, true))
		b.tooltip_text = "Touche %s : poser / sauter.  Clic droit ou Maj+touche : effacer" % hk[c]
		w.hot.append(b)
	var ll := Label.new()
	ll.text = "  LOOP"
	ll.add_theme_font_size_override("font_size", 11)
	hc.add_child(ll)
	var lk: Array = ["F1", "F2", "F3", "F4"] if i == 0 else ["F5", "F6", "F7", "F8"]
	w.loops = []
	for c in 4:
		var b := _small(_btn(" %d " % int(LOOP_SIZES[c]), _loop.bind(i, LOOP_SIZES[c]), hc))
		b.tooltip_text = "Boucle %d temps (touche %s)" % [int(LOOP_SIZES[c]), lk[c]]
		w.loops.append(b)
	var roll := _small(Button.new())
	roll.text = "ROLL"
	roll.tooltip_text = "Maintenir (touche %s)" % kn.call(km.roll)
	roll.focus_mode = Control.FOCUS_NONE
	roll.button_down.connect(_roll.bind(i, true))
	roll.button_up.connect(_roll.bind(i, false))
	hc.add_child(roll)
	var ph := HBoxContainer.new()
	vb.add_child(ph)
	var pl := Label.new()
	pl.text = "TEMPO"
	ph.add_child(pl)
	w.pitch = HSlider.new()
	w.pitch.min_value = 0.75
	w.pitch.max_value = 1.35
	w.pitch.step = 0.0005
	w.pitch.value = 1.0
	w.pitch.focus_mode = Control.FOCUS_NONE
	w.pitch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w.pitch.value_changed.connect(func(v): d.set_pitch(v))
	ph.add_child(w.pitch)
	_btn("0", func():
		d.set_pitch(1.0)
		w.pitch.set_value_no_signal(1.0), ph)


func _mixer_panel(parent: Node) -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	parent.add_child(vb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	vb.add_child(hb)
	for i in 2:
		var d := decks[i]
		var w: Dictionary = dw[i]
		w.high = _vslider("HI", -26, 6, 0, func(v): d.set_eq("high", v), hb)
		w.mid = _vslider("MID", -26, 6, 0, func(v): d.set_eq("mid", v), hb)
		w.low = _vslider("LOW", -26, 6, 0, func(v): d.set_eq("low", v), hb)
		w.filt = _vslider("FILT", -1, 1, 0, func(v): d.set_filter(v), hb)
		w.vol = _vslider("VOL " + ["A", "B"][i], 0, 1, 0.8, func(v): d.fader = v, hb)
		var vu := ProgressBar.new()
		vu.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
		vu.show_percentage = false
		vu.custom_minimum_size = Vector2(8, 82)
		vu.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var vf := StyleBoxFlat.new()
		vf.bg_color = Color(0.2, 1, 0.4)
		vf.set_corner_radius_all(2)
		vu.add_theme_stylebox_override("fill", vf)
		hb.add_child(vu)
		w.vu = vu
		if i == 0:
			var sep := VSeparator.new()
			sep.custom_minimum_size.x = 10
			hb.add_child(sep)
	lbl_sync.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sync.add_theme_font_size_override("font_size", 12)
	vb.add_child(lbl_sync)
	var xr := HBoxContainer.new()
	vb.add_child(xr)
	var la := Label.new()
	la.text = "A"
	xr.add_child(la)
	xf_slider.min_value = 0
	xf_slider.max_value = 1
	xf_slider.step = 0.01
	xf_slider.value = 0.5
	xf_slider.focus_mode = Control.FOCUS_NONE
	xf_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xf_slider.value_changed.connect(_set_xfader)
	xr.add_child(xf_slider)
	var lb := Label.new()
	lb.text = "B"
	xr.add_child(lb)
	# FX
	var fx := GridContainer.new()
	fx.columns = 4
	vb.add_child(fx)
	for i in 2:
		for slot in Deck.FX_NAMES:
			var b := Button.new()
			b.toggle_mode = true
			b.focus_mode = Control.FOCUS_NONE
			b.text = Deck.FX_NAMES[slot] + " " + ["A", "B"][i]
			b.add_theme_font_size_override("font_size", 11)
			var need := "fx" if slot <= 4 else "fxpro"
			b.disabled = not Game.has_gear(need)
			if b.disabled:
				b.tooltip_text = "À acheter : " + ("Mixer FX" if need == "fx" else "Rack FX Pro")
			var d := decks[i]
			b.toggled.connect(func(on): d.set_fx(slot, on))
			fx.add_child(b)
	# Pads
	var pr := HBoxContainer.new()
	vb.add_child(pr)
	var pk := ["W", "X", "C", "B", "N"]
	for p in Synth.PADS.size():
		var b := _small(_btn("%s [%s]" % [Synth.PADS[p].to_upper(), pk[p]], _pad.bind(p), pr))
		b.disabled = not Game.has_gear("sampler")


func _build_help() -> void:
	_center_panel(help, venue.color)
	var l := Label.new()
	l.text = """AIDE  (Tab pour fermer)

DECK A : A play | Z cue | E sync | R tap | Q coupe basses | S/D nudge | T roll (maintenir) | G casque
         1 2 3 4 hot cues (Maj = effacer) | F1 F2 F3 F4 boucles 1/2/4/8 temps
DECK B : U play | I cue | O sync | P tap | J coupe basses | K/L nudge | M roll (maintenir) | H casque
         7 8 9 0 hot cues (Maj = effacer) | F5 F6 F7 F8 boucles 1/2/4/8 temps
PADS   : W sirène | X airhorn | C cris | B laser | N impact   (Sampler requis)
Flèches gauche/droite : crossfader | Flèche bas : centre | V : caméra | Échap : pause
Caméra libre : clic droit = tourner, clic molette = déplacer, molette = zoom
Clic sur la petite barre sous la forme d'onde = se déplacer dans le morceau

CHAUFFER LA FOULE
- Jamais de silence, jamais de trainwreck (deux morceaux décalés).
- Transition propre : SYNC, coupe les basses du nouveau, monte-le, échange les basses.
- DROPS : la foule les détecte toute seule ! Fais disparaître les basses au moins 4 temps
  (breakdown du morceau, LOW coupé, filtre passe-haut) puis fais-les revenir d'un coup.
- CASQUE : pré-écoute une platine sans que le public l'entende (crossfader/volume fermés)."""
	help.add_child(l)


func _build_pause() -> void:
	_center_panel(pause_panel, venue.color)
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var vb := VBoxContainer.new()
	pause_panel.add_child(vb)
	var l := Label.new()
	l.text = "PAUSE"
	l.add_theme_font_size_override("font_size", 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(l)
	_btn("Reprendre", _toggle_pause, vb)
	_btn("Terminer le set", func():
		get_tree().paused = false
		pause_panel.visible = false
		_finish(), vb)


func _update_ui(delta: float) -> void:
	msg_time -= delta
	lbl_msg.modulate.a = clampf(msg_time * 2.0, 0.0, 1.0)
	toast_time -= delta
	lbl_toast.modulate.a = clampf(toast_time, 0.0, 1.0)
	if mode != "career":
		lbl_time.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	else:
		var left := maxf(venue.len - elapsed, 0.0)
		lbl_time.text = "%d:%02d" % [int(left) / 60, int(left) % 60] + ("" if started else "  (démarre au 1er PLAY)")
		if marathon:
			var hrs: float = 23.0 + elapsed / venue.len * 8.0
			lbl_time.text = "%02d:%02d  ·  FATIGUE %d %%  ·  Y = boire" % [int(hrs) % 24, int(fmod(hrs, 1.0) * 60), int(m_fat)]
	bar_energy.value = energy
	bar_rival.value = rival_energy
	var c: Color = Color.RED.lerp(Color.YELLOW, energy / 50.0) if energy < 50 else Color.YELLOW.lerp(Color(0.2, 1, 0.3), (energy - 50) / 50.0)
	energy_fill.bg_color = c
	energy_fill.shadow_color = Color(c, 0.5)
	energy_fill.shadow_size = 6 if energy > 80 else 0
	lbl_combo.text = ("COMBO x%d   " % combo if combo > 0 else "") + ("DROPS %d" % drops if drops > 0 else "") + ("   MONTÉE..." if buildup else "")
	lbl_money.text = "%d €   ·   REP %d" % [Game.money, Game.reputation]
	lbl_cam.text = "[V] " + Club.CAM_NAMES[club.cam_mode]
	for i in 2:
		var d := decks[i]
		var w: Dictionary = dw[i]
		var lvl := d.output() * (0.55 + 0.45 * pow(1.0 - d.phase(), 2.0)) * 100.0
		w.vu.value = lerpf(w.vu.value, lvl, 0.5)
		(w.vu.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = Color(0.2, 1, 0.4).lerp(Color(1, 0.2, 0.1), w.vu.value / 100.0)
		for c2 in 4:
			w.hot[c2].modulate = Color(1, 0.8, 0.2) if d.hot_cues[c2] >= 0.0 else Color.WHITE
			w.loops[c2].modulate = Color(0.3, 1, 0.4) if d.loop_on and not d.rolling and is_equal_approx(d.loop_beats, LOOP_SIZES[c2]) else Color.WHITE
		w.phones.button_pressed = d.headphone
		if not d.has_track():
			w.info.text = "Aucun morceau"
			w.beats.text = ""
			continue
		var pos := d.position()
		var bpm_txt := "%.1f BPM" % d.bpm() + ("" if d.track.known else " (?)")
		w.info.text = "%s  (%+.1f %%)   %d:%02d / %d:%02d%s" % [bpm_txt, (d.pitch - 1.0) * 100.0, int(pos) / 60, int(pos) % 60, int(d.length()) / 60, int(d.length()) % 60, "   AU CASQUE" if d.headphone else ""]
		var bi := posmod(int(floorf(d.beat_pos())), 4)
		var s := ""
		for k in 4:
			s += ("[X]" if k == bi and d.is_playing() else "[ ]")
		w.beats.text = s
		w.play.text = ("PAUSE" if d.is_playing() else "PLAY") + " [%s]" % OS.get_keycode_string(KEYS[i].play)
		w.play.modulate = Color(0.4, 1, 0.4) if d.is_playing() else Color.WHITE
	if decks[0].is_playing() and decks[1].is_playing():
		var ph := absf(wrapf(decks[0].phase() - decks[1].phase(), -0.5, 0.5))
		var bd := absf(decks[0].bpm() - decks[1].bpm())
		var ok: bool = ph < 0.08 and bd / decks[1].bpm() < 0.012
		lbl_sync.text = ("SYNC OK" if ok else "DÉCALÉ") + "  (écart %.2f BPM / %.2f temps)" % [bd, ph]
		lbl_sync.add_theme_color_override("font_color", Color(0.3, 1, 0.4) if ok else Color(1, 0.3, 0.3))
	else:
		lbl_sync.text = ""
