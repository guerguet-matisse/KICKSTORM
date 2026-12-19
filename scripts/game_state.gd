extends Node
## Etat global : carriere, boutique, succes, classement, sauvegarde, bibliotheque.

signal achievement(title: String)

const SAVE_PATH := "user://kickstorm_save.cfg"
const CACHE := "user://cache/"

# Lieux reels. crowd = public anime en detail, far = public de fond (GPU), event_day = festival annuel (jour de l'annee de 112 j)
const VENUES := [
	{"id": "rex", "name": "Rex Club", "city": "paris", "desc": "Club mythique en sous-sol, sous le cinéma Le Grand Rex", "rep": 0, "eco": 90, "crowd": 450, "far": 0, "pay": 90, "len": 180, "size": 14.0, "color": Color(1.0, 0.15, 0.2), "outdoor": false},
	{"id": "crossclub", "name": "Cross Club", "city": "prague", "desc": "Club industriel couvert de sculptures en métal steampunk", "rep": 15, "eco": 110, "crowd": 500, "far": 0, "pay": 160, "len": 210, "size": 16.0, "color": Color(1.0, 0.55, 0.1), "outdoor": false},
	{"id": "tresor", "name": "Tresor", "city": "berlin", "desc": "Sous-sol de béton aux grilles et coffres-forts, dans le Kraftwerk", "rep": 25, "eco": 120, "crowd": 550, "far": 250, "pay": 220, "len": 240, "size": 16.0, "color": Color(0.9, 0.9, 1.0), "outdoor": false},
	{"id": "fabric", "name": "Fabric", "city": "london", "desc": "Ancienne chambre froide de Farringdon, arches en brique, sol vibrant (Room One)", "rep": 45, "eco": 180, "crowd": 600, "far": 1000, "pay": 380, "len": 240, "size": 20.0, "color": Color(0.2, 0.5, 1.0), "outdoor": false},
	{"id": "razzmatazz", "name": "Razzmatazz", "city": "barcelona", "desc": "Ancien entrepôt industriel de Poblenou avec galeries", "rep": 60, "eco": 200, "crowd": 600, "far": 2400, "pay": 450, "len": 240, "size": 22.0, "color": Color(1.0, 0.2, 0.7), "outdoor": false},
	{"id": "berghain", "name": "Berghain", "city": "berlin", "desc": "Salle des turbines d'une ancienne centrale : béton brut, 18 m sous plafond, environ 1 500 personnes", "rep": 80, "eco": 220, "crowd": 600, "far": 900, "pay": 650, "len": 300, "size": 24.0, "color": Color(0.85, 0.1, 0.1), "outdoor": false},
	{"id": "womb", "name": "WOMB", "city": "tokyo", "desc": "Club de Shibuya sur plusieurs étages, célèbre pour sa boule à facettes géante", "rep": 110, "eco": 170, "crowd": 550, "far": 450, "pay": 900, "len": 270, "size": 18.0, "color": Color(0.3, 0.9, 1.0), "outdoor": false},
	{"id": "amnesia", "name": "Amnesia", "city": "ibiza", "desc": "Main Room d'Ibiza et ses canons à glace", "rep": 130, "eco": 300, "crowd": 600, "far": 4400, "pay": 1300, "len": 300, "size": 28.0, "color": Color(0.6, 0.2, 1.0), "outdoor": false},
	{"id": "gashouder", "name": "Gashouder", "city": "amsterdam", "desc": "Ancien gazomètre rond de 55 m de diamètre, toit d'acier en fleur, plus de 3 500 personnes", "rep": 150, "eco": 300, "crowd": 600, "far": 3400, "pay": 1600, "len": 300, "size": 28.0, "color": Color(1.0, 0.75, 0.3), "outdoor": false},
	{"id": "printworks", "name": "Printworks", "city": "london", "desc": "Ancienne imprimerie de Canada Water (Press Halls), rampe de lumière géante, 6 000 personnes", "rep": 180, "eco": 300, "crowd": 600, "far": 5400, "pay": 2000, "len": 300, "size": 34.0, "color": Color(1.0, 0.3, 0.1), "outdoor": false},
	{"id": "fuse", "name": "Fuse", "city": "brussels", "desc": "Club techno historique de Bruxelles (depuis 1994) : brique, plafond bas, néons rouges", "rep": 60, "eco": 200, "crowd": 600, "far": 600, "pay": 520, "len": 270, "size": 20.0, "color": Color(1.0, 0.1, 0.15), "outdoor": false},
	{"id": "patrick", "name": "Patrick Miller", "city": "mexico", "desc": "Immense entrepôt de Mexico : cabine surélevée, lasers, peinture fluo", "rep": 140, "eco": 260, "crowd": 600, "far": 1600, "pay": 1400, "len": 300, "size": 30.0, "color": Color(1.0, 0.1, 0.8), "outdoor": false},
	{"id": "bassiani", "name": "Bassiani", "city": "tbilisi", "desc": "Club dans l'ancienne piscine du stade Dinamo Arena, 1 200 personnes", "rep": 160, "eco": 240, "crowd": 600, "far": 600, "pay": 1500, "len": 300, "size": 24.0, "color": Color(0.3, 0.6, 1.0), "outdoor": false},
	{"id": "dedge", "name": "D-Edge", "city": "saopaulo", "desc": "Club de São Paulo aux murs et au plafond entièrement couverts de LED", "rep": 180, "eco": 220, "crowd": 600, "far": 300, "pay": 1700, "len": 300, "size": 20.0, "color": Color(0.1, 1.0, 0.7), "outdoor": false},
	{"id": "ziggo", "name": "Ziggo Dome", "city": "amsterdam", "desc": "Salle noire « black box » de Verknipt, 12 000 ravers sur le parterre et les anneaux", "rep": 230, "eco": 350, "crowd": 600, "far": 11400, "pay": 3500, "len": 330, "size": 40.0, "color": Color(1.0, 0.1, 0.3), "outdoor": false},
	{"id": "sucriere", "name": "Nuits Sonores (La Sucrière)", "city": "lyon", "desc": "Festival lyonnais de mai : les nuits dans l'ancien entrepôt sucrier de La Sucrière, au bord de la Saône", "rep": 170, "eco": 300, "crowd": 600, "far": 7400, "pay": 3000, "len": 300, "size": 40.0, "color": Color(1.0, 0.85, 0.2), "outdoor": false, "event_day": 17},
	{"id": "hartplaza", "name": "Hart Plaza (Movement)", "city": "detroit", "desc": "Festival Movement au bord de la rivière de Detroit, près de la fontaine Dodge", "rep": 260, "eco": 320, "crowd": 600, "far": 34400, "pay": 4000, "len": 330, "size": 46.0, "color": Color(0.2, 1.0, 0.5), "outdoor": true, "event_day": 25},
	{"id": "dour", "name": "Dour Festival", "city": "dour", "desc": "Festival belge sur le site minier de la Machine à Feu, face au terril", "rep": 220, "eco": 320, "crowd": 600, "far": 49400, "pay": 3800, "len": 330, "size": 48.0, "color": Color(1.0, 0.85, 0.1), "outdoor": true, "event_day": 40},
	{"id": "awakenings", "name": "Awakenings", "city": "hilvarenbeek", "desc": "Festival techno de Beekse Bergen entre forêt et lac, jusqu'à 80 000 personnes", "rep": 300, "eco": 350, "crowd": 600, "far": 79400, "pay": 5500, "len": 360, "size": 52.0, "color": Color(1.0, 0.3, 0.1), "outdoor": true, "event_day": 37},
	{"id": "monegros", "name": "Monegros Desert Festival", "city": "fraga", "desc": "22 h de rave dans le désert de Fraga, scène de 80 m de long", "rep": 350, "eco": 350, "crowd": 600, "far": 49400, "pay": 6500, "len": 360, "size": 56.0, "color": Color(1.0, 0.55, 0.2), "outdoor": true, "event_day": 47},
	{"id": "gelredome", "name": "Qlimax (GelreDome)", "city": "arnhem", "desc": "Stade couvert d'Arnhem, une seule scène, 350 enceintes suspendues, pyrotechnie", "rep": 420, "eco": 380, "crowd": 600, "far": 29400, "pay": 9000, "len": 390, "size": 60.0, "color": Color(1.0, 0.0, 0.25), "outdoor": false, "event_day": 75},
	{"id": "arena", "name": "Verknipt ArenA (Johan Cruijff ArenA)", "city": "amsterdam", "desc": "La plus grande rave hard techno du monde : 40 000 ravers, scène 360° au centre", "rep": 500, "eco": 420, "crowd": 600, "far": 39400, "pay": 15000, "len": 420, "size": 64.0, "color": Color(1.0, 1.0, 1.0), "outdoor": false, "event_day": 33, "center": true},
]

const SHOP := [
	{"id": "speakers", "name": "Enceintes Pro", "desc": "+15 % de gain d'énergie", "price": 300},
	{"id": "sampler", "name": "Sampler", "desc": "Débloque les 5 pads (sirène, airhorn...)", "price": 350},
	{"id": "fx", "name": "Mixer FX", "desc": "Débloque Reverb et Echo", "price": 400},
	{"id": "smoke", "name": "Machine à fumée", "desc": "+5 % d'énergie, brouillard", "price": 250},
	{"id": "lasers", "name": "Show lasers", "desc": "+10 % d'énergie, lasers", "price": 550},
	{"id": "fxpro", "name": "Rack FX Pro", "desc": "Débloque Flanger et Bitcrush", "price": 700},
	{"id": "ledwall", "name": "Mur LED", "desc": "+15 % d'énergie, écran géant", "price": 900},
	{"id": "lightspro", "name": "Lyres Pro", "desc": "+10 % d'énergie, plus de projecteurs", "price": 1200},
	{"id": "sparks", "name": "Sparkulars", "desc": "+5 % d'énergie, fontaines d'étincelles", "price": 1000},
	{"id": "pyro", "name": "Pyrotechnie", "desc": "+10 % d'énergie, jets de flammes, boules de feu, rampe de feu", "price": 1800},
	{"id": "fireworks", "name": "Feux d'artifice", "desc": "+5 % d'énergie, feux d'artifice sur les gros drops (plein air)", "price": 2500},
	{"id": "bubbles", "name": "Canons à bulles", "desc": "+3 % d'énergie, pluie de bulles lumineuses sur les breaks", "price": 1500},
	{"id": "co2jets", "name": "Jets CO2 cryo", "desc": "+6 % d'énergie, rafales de CO2 sur les kicks quand ça tape fort", "price": 2800},
	{"id": "laser_robots", "name": "Lasers robotisés", "desc": "+8 % d'énergie, faisceaux qui balaient la foule et tunnel laser", "price": 3500},
	{"id": "sparkfall", "name": "Cascade d'étincelles", "desc": "+6 % d'énergie, rideau d'étincelles qui tombe du pont lumière", "price": 4000},
	{"id": "kinetic", "name": "Kinetic lights", "desc": "+8 % d'énergie, matrice de barres lumineuses qui montent et descendent", "price": 5000},
	{"id": "flamewall", "name": "Mur de flammes", "desc": "+8 % d'énergie, 12 jets de flammes en chenillard devant la scène", "price": 6000},
	{"id": "hologram", "name": "Hologramme", "desc": "+8 % d'énergie, ton logo géant en hologramme au-dessus de la scène", "price": 9000},
	{"id": "drones", "name": "Show de drones", "desc": "+10 % d'énergie, 150 drones lumineux en formation au-dessus du public", "price": 12000},
]

const ACHIEVEMENTS := {
	"first_set": "Premier set",
	"transition": "Première transition propre",
	"combo5": "Combo x5",
	"full_energy": "Énergie à 100 %",
	"clean_set": "Set complet sans trainwreck",
	"drops10": "Faiseur de drops (10 drops dans un set)",
	"own_track": "Mes propres sons (jouer un de tes fichiers)",
	"loop": "Boucleur (utiliser une boucle)",
	"pads20": "Sampler fou (20 pads dans un set)",
	"all_gear": "Équipé à fond (tout le matériel)",
	"fest": "Tête d'affiche (jouer à Awakenings)",
	"arena": "Arène (jouer à la Verknipt ArenA)",
	"rich": "10 000 EUR gagnés",
	"tour": "Sur la route (finir une tournée)",
	"top100": "Entrer au Top 100 DJ Mag",
	"nemesis": "Vengeance (battre ton ennemi juré)",
	"remix": "Remixeur (livrer un remix)",
	"producer": "Producteur (créer un morceau au studio)",
	"marathon": "Marathonien (finir un set marathon)",
	"moment": "Moment de légende (vivre un moment unique)",
	"viral": "Viral (un post explose sur les réseaux)",
	"tutorial": "Diplômé (finir le tutoriel)",
	"legend": "LÉGENDE (réussir le Set de légende)",
	"label": "Patron de label",
	"party": "Organisateur (réussir ta propre soirée)",
	"incident": "Sang-froid (gérer une coupure de courant)",
}

var money := 0
var reputation := 0
var gear := {}
var gigs_done := 0
var best_energy := 0.0
var bpm_overrides := {}
var unlocked := {}
var board := {}
var total_earned := 0
var quality := 2  # 0 bas, 1 moyen, 2 ultra
var dj_name := "Fantasm"
var avatar := {}
var booth := {"col": -1, "led_logo": true, "laser_name": true}
var cr := {}
var volume := 0.8

var tracks: Array = []
var pads: Array[AudioStreamWAV] = []
var tracks_ready := false
var load_progress := 0
var load_total := 1
var load_label := ""


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(CACHE)
	load_game()
	if avatar.is_empty():
		avatar = DJModel.default_avatar()
	if cr.is_empty():
		cr = Career.new_career()
		Career.gen_offers()
	apply_settings.call_deferred()
	apply_window.call_deferred()


func has_gear(id: String) -> bool:
	return gear.get(id, false)


func energy_mult() -> float:
	var bonus := {"speakers": 0.15, "smoke": 0.05, "lasers": 0.10, "ledwall": 0.15, "lightspro": 0.10, "pyro": 0.10, "sparks": 0.05, "fireworks": 0.05,
		"bubbles": 0.03, "co2jets": 0.06, "laser_robots": 0.08, "sparkfall": 0.06, "kinetic": 0.08, "flamewall": 0.08, "hologram": 0.08, "drones": 0.10}
	var m := 1.0
	for k in bonus:
		if has_gear(k):
			m += bonus[k]
	return m


func buy(item: Dictionary) -> bool:
	if has_gear(item.id) or money < item.price:
		return false
	money -= item.price
	gear[item.id] = true
	if SHOP.all(func(s): return has_gear(s.id)):
		unlock("all_gear")
	save_game()
	return true


func unlock(id: String) -> void:
	if unlocked.has(id) or not ACHIEVEMENTS.has(id):
		return
	unlocked[id] = Time.get_date_string_from_system()
	achievement.emit(ACHIEVEMENTS[id])
	save_game()


func add_score(venue_id: String, avg: float, pay: int) -> int:
	var list: Array = board.get(venue_id, [])
	var entry := {"score": snappedf(avg, 0.1), "pay": pay, "date": Time.get_date_string_from_system()}
	list.append(entry)
	list.sort_custom(func(a, b): return a.score > b.score)
	if list.size() > 5:
		list.resize(5)
	board[venue_id] = list
	return list.find(entry)


func save_game() -> void:
	var c := ConfigFile.new()
	c.set_value("career", "money", money)
	c.set_value("career", "reputation", reputation)
	c.set_value("career", "gear", gear)
	c.set_value("career", "gigs", gigs_done)
	c.set_value("career", "best", best_energy)
	c.set_value("career", "earned", total_earned)
	c.set_value("career", "unlocked", unlocked)
	c.set_value("career", "board", board)
	c.set_value("tracks", "bpm", bpm_overrides)
	c.set_value("settings", "quality", quality)
	c.set_value("career2", "data", cr)
	c.set_value("career2", "name", dj_name)
	c.set_value("career2", "avatar", avatar)
	c.set_value("career2", "booth", booth)
	c.set_value("settings", "volume", volume)
	c.set_value("settings", "fullscreen", fullscreen)
	c.set_value("settings", "ui_scale", ui_scale)
	c.save(SAVE_PATH)


func load_game() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) != OK:
		return
	money = c.get_value("career", "money", 0)
	reputation = c.get_value("career", "reputation", 0)
	gear = c.get_value("career", "gear", {})
	gigs_done = c.get_value("career", "gigs", 0)
	best_energy = c.get_value("career", "best", 0.0)
	total_earned = c.get_value("career", "earned", 0)
	unlocked = c.get_value("career", "unlocked", {})
	board = c.get_value("career", "board", {})
	bpm_overrides = c.get_value("tracks", "bpm", {})
	quality = c.get_value("settings", "quality", 2)
	cr = c.get_value("career2", "data", {})
	dj_name = c.get_value("career2", "name", "Fantasm")
	avatar = c.get_value("career2", "avatar", {})
	booth = c.get_value("career2", "booth", booth)
	volume = c.get_value("settings", "volume", 0.8)
	fullscreen = c.get_value("settings", "fullscreen", true)
	ui_scale = c.get_value("settings", "ui_scale", 1.0)


var fullscreen := true
var ui_scale := 1.0


## Plein ecran exclusif (cache la barre des taches) ou fenetre
func apply_window() -> void:
	get_tree().root.content_scale_factor = ui_scale
	if OS.has_feature("editor") and DisplayServer.get_name() == "headless":
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		# fenetre a 85 % de la zone utile de l'ecran (hors barre des taches), en 16:9
		var ur := DisplayServer.screen_get_usable_rect()
		var w := int(ur.size.x * 0.85)
		var h := int(w * 9.0 / 16.0)
		if h > ur.size.y * 0.88:
			h = int(ur.size.y * 0.88)
			w = int(h * 16.0 / 9.0)
		DisplayServer.window_set_size(Vector2i(w, h))
		DisplayServer.window_set_position(ur.position + (ur.size - Vector2i(w, h)) / 2)


func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply_window()
	save_game()


func _unhandled_key_input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k and k.pressed and not k.echo and (k.keycode == KEY_F11 or (k.keycode == KEY_ENTER and k.alt_pressed)):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()


func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	var vp := get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][quality]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if quality >= 1 else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.scaling_3d_scale = 0.75 if quality == 0 else 1.0


func reset_career() -> void:
	money = 0
	reputation = 0
	gear = {}
	gigs_done = 0
	best_energy = 0.0
	total_earned = 0
	unlocked = {}
	board = {}
	cr = Career.new_career()
	Career.gen_offers()
	save_game()


# ---------- Bibliotheque (appelee dans un thread) ----------

func music_dir() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://music")
	return OS.get_executable_path().get_base_dir().path_join("music")


## Studio : enregistre une production dans le dossier musique et l'ajoute a la bibliotheque
func add_production(title: String, p: Dictionary, w: AudioStreamWAV) -> Dictionary:
	var safe := ""
	for ch in title:
		if not ch in "\\/:*?\"<>|" and ch.unicode_at(0) >= 32:
			safe += ch
	safe = safe.strip_edges()
	if safe == "":
		safe = "Production"
	var dn := ""
	for ch in dj_name:
		if not ch in "\\/:*?\"<>|" and ch.unicode_at(0) >= 32:
			dn += ch
	var fname := "%s - %s %dbpm.wav" % [dn.strip_edges() if dn.strip_edges() != "" else "DJ", safe, int(p.bpm)]
	DirAccess.make_dir_recursive_absolute(music_dir())
	w.loop_mode = AudioStreamWAV.LOOP_DISABLED
	w.save_to_wav(music_dir().path_join(fname))
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var key := "prod_" + fname.md5_text()
	var ana := _analysis(key, w, false)
	var t := {"name": fname.get_basename(), "file": fname, "bpm": float(p.bpm), "known": true, "offset": 0.0, "stream": w, "gen": false,
		"lead": p.lead, "wave": ana, "key": key, "prod": true}
	t.offset = Analyzer.find_offset(ana.get("bass", PackedFloat32Array()), float(p.bpm), ana.get("hop", 0.01))
	tracks.append(t)
	unlock("producer")
	save_game()
	return t


func _music_files() -> Array:
	var dir := music_dir()
	var d := DirAccess.open(dir)
	if d == null:
		DirAccess.make_dir_recursive_absolute(dir)
		return []
	var out := []
	for f in d.get_files():
		if f.get_extension().to_lower() in ["mp3", "ogg", "wav"]:
			out.append(f)
	out.sort()
	return out


func build_library(only_music := false) -> Array:
	var files := _music_files()
	load_progress = 0
	load_total = (0 if only_music else Synth.PRESETS.size() + Synth.PADS.size()) + files.size()
	var out := []
	if not only_music:
		pads.clear()
		for i in Synth.PADS.size():
			load_label = "Pad : " + Synth.PADS[i]
			pads.append(_cached_wav("pad_v%d_%d" % [Synth.VERSION, i], func(): return Synth.render_pad(i), false))
			load_progress += 1
		for p in Synth.PRESETS:
			load_label = "Son généré : " + p.name
			var key := "gen_v%d_%d" % [Synth.VERSION, p.seed]
			var w := _cached_wav(key, func(): return Synth.render(p), true)
			var t := {"name": p.name, "bpm": p.bpm, "known": true, "offset": 0.0, "stream": w, "gen": true, "lead": p.lead}
			var ana := _analysis(key, w, false)
			t.wave = ana
			out.append(t)
			load_progress += 1
	else:
		out = tracks.filter(func(t): return t.gen)
	var re := RegEx.new()
	re.compile("(?i)(\\d{2,3})\\s*bpm")
	for f in files:
		load_label = "Analyse : " + f
		var path: String = music_dir().path_join(f)
		var stream: AudioStream = null
		match f.get_extension().to_lower():
			"mp3": stream = AudioStreamMP3.load_from_file(path)
			"ogg": stream = AudioStreamOggVorbis.load_from_file(path)
			"wav": stream = AudioStreamWAV.load_from_file(path)
		load_progress += 1
		if stream == null:
			continue
		var fa := FileAccess.open(path, FileAccess.READ)
		var key: String = "f_" + (f + str(fa.get_length() if fa else 0)).md5_text()
		var bpm := 0.0
		var m := re.search(f)
		if m:
			bpm = float(m.get_string(1))
		if bpm_overrides.has(f):
			bpm = bpm_overrides[f]
		var ana := _analysis(key, stream, bpm <= 0.0)
		if bpm <= 0.0:
			bpm = ana.get("bpm", 0.0)
		var known := bpm > 0.0
		if not known:
			bpm = 150.0
		var t := {"name": f.get_basename(), "file": f, "bpm": bpm, "known": known, "offset": 0.0, "stream": stream, "gen": false, "lead": "", "wave": ana, "key": key}
		t.offset = Analyzer.find_offset(ana.get("bass", PackedFloat32Array()), bpm, ana.get("hop", 0.01))
		out.append(t)
	load_label = ""
	return out


func _cached_wav(key: String, make: Callable, loop: bool) -> AudioStreamWAV:
	var path := CACHE + key + ".wav"
	if FileAccess.file_exists(path):
		var w := AudioStreamWAV.load_from_file(path)
		if w:
			if loop:
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = w.data.size() / 2
			return w
	var gen: AudioStreamWAV = make.call()
	gen.save_to_wav(path)
	return gen


func _analysis(key: String, stream: AudioStream, want_bpm: bool) -> Dictionary:
	var path := CACHE + key + ".ana2"
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		var d = f.get_var()
		if d is Dictionary and (not want_bpm or d.get("bpm", 0.0) > 0.0):
			return d
	var res := Analyzer.analyze(stream, want_bpm)
	var fw := FileAccess.open(path, FileAccess.WRITE)
	if fw:
		fw.store_var(res)
	return res


func set_track_bpm(t: Dictionary, bpm: float) -> void:
	t.bpm = bpm
	t.known = true
	if not t.gen:
		bpm_overrides[t.file] = bpm
		t.offset = Analyzer.find_offset(t.wave.get("bass", PackedFloat32Array()), bpm, t.wave.get("hop", 0.01))
		save_game()
