extends Node
## Ecrans : chargement, menu (carriere, boutique, succes/classement, musique), set, resultats.

var layer := CanvasLayer.new()
var screen: Control
var gig: Gig
var thread: Thread
var loading_lbl: Label
var loading_bar: ProgressBar
var tab := 0
var demo_club: Club
var demo_music := AudioStreamPlayer.new()
var demo_beats := 0
var demo_last := 0.0

const ACCENT := Color(1.0, 0.2, 0.35)


func _ready() -> void:
	_setup_master()
	add_child(layer)
	_load(false)


func _setup_master() -> void:
	if AudioServer.get_bus_effect_count(0) > 0:
		return
	var comp := AudioEffectCompressor.new()
	comp.threshold = -12.0
	comp.ratio = 3.0
	AudioServer.add_bus_effect(0, comp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.5
	AudioServer.add_bus_effect(0, lim)


func _load(only_music: bool) -> void:
	_show_loading()
	thread = Thread.new()
	thread.start(func():
		var out := Game.build_library(only_music)
		call_deferred("_loaded", out))


func _loaded(out: Array) -> void:
	thread.wait_to_finish()
	Game.tracks = out
	Game.tracks_ready = true
	_show_menu()


func _process(d: float) -> void:
	if demo_club:
		var bpm := 150.0
		var pos := demo_music.get_playback_position() if demo_music.playing else Time.get_ticks_msec() / 1000.0
		var beat := fposmod(pos * bpm / 60.0, 1.0)
		if beat < demo_last - 0.5:
			demo_beats += 1
			if demo_beats % 64 == 0:
				demo_club.on_drop(0.9)
		demo_last = beat
		var build := demo_beats % 64 >= 56
		demo_club.update(d, {"energy": 88.0, "beat": beat, "bass": 0.0 if build else 0.5 * pow(1.0 - beat, 2.0), "playing": true,
			"ratio": 1.0, "buildup": build, "silence": false, "xf": 0.5,
			"decks": [{"playing": true, "loaded": true, "fader": 0.8, "eq": {"high": 0.0, "mid": 0.0, "low": 0.0}, "out": 0.6, "pitch": 1.0},
				{"playing": false, "loaded": true, "fader": 0.0, "eq": {"high": 0.0, "mid": 0.0, "low": -26.0}, "out": 0.0, "pitch": 1.0}]})
	if loading_lbl and is_instance_valid(loading_lbl):
		loading_lbl.text = Game.load_label
		loading_bar.value = float(Game.load_progress) / maxf(Game.load_total, 1) * 100.0


func _start_demo() -> void:
	if demo_club:
		return
	var v: Dictionary = Career.venue_by_id("awakenings").duplicate()
	v.crowd = 70
	v.far = 1200
	demo_club = Club.new()
	demo_club.demo = true
	add_child(demo_club)
	move_child(demo_club, 0)
	demo_club.build(v)
	if Game.tracks.size() > 0 and not demo_music.is_inside_tree():
		add_child(demo_music)
	if Game.tracks.size() > 0:
		demo_music.stream = Game.tracks[0].stream
		demo_music.volume_db = -12.0
		demo_music.play()


func _stop_demo() -> void:
	if demo_club:
		demo_club.queue_free()
		demo_club = null
	demo_music.stop()


# ---------------- Utilitaires UI ----------------

func _clear() -> void:
	if screen:
		screen.queue_free()
	screen = Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.theme = UITheme.make(ACCENT, 16)
	layer.add_child(screen)
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = _bg_grad()
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.modulate.a = 1.0 if demo_club else 0.0
	screen.add_child(bg)
	if not demo_club:
		var solid := ColorRect.new()
		solid.color = UITheme.BG
		solid.set_anchors_preset(Control.PRESET_FULL_RECT)
		screen.add_child(solid)
	screen.modulate.a = 0.0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.25)


var _bg_tex: GradientTexture2D


## Degrade horizontal : sombre a gauche (navigation) et en bas, la scene 3D reste visible a droite
func _bg_grad() -> GradientTexture2D:
	if _bg_tex:
		return _bg_tex
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.022, 0.03, 0.97))
	g.add_point(0.32, Color(0.02, 0.022, 0.03, 0.86))
	g.set_color(g.get_point_count() - 1, Color(0.02, 0.022, 0.03, 0.45))
	_bg_tex = GradientTexture2D.new()
	_bg_tex.gradient = g
	_bg_tex.width = 256
	_bg_tex.height = 4
	return _bg_tex


func _title(text: String, size: int, parent: Node, col := ACCENT) -> Label:
	var l := Label.new()
	l.text = text.to_upper() if size >= 20 else text
	l.add_theme_font_override("font", UITheme.font("head" if size >= 30 else "bold"))
	l.add_theme_font_size_override("font_size", int(size * 1.12))
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l


func _label(text: String, parent: Node, size := 0) -> Label:
	var l := Label.new()
	l.text = text
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	parent.add_child(l)
	return l


func _btn(text: String, cb: Callable, parent: Node, disabled := false) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = disabled
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _card(parent: Node, col: Color) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := UITheme.sb(UITheme.PANEL, UITheme.LINE, 1, 4)
	s.border_color = col
	s.border_width_left = 3
	s.border_width_top = 0
	s.border_width_right = 0
	s.border_width_bottom = 0
	s.shadow_color = Color(0, 0, 0, 0.4)
	s.shadow_size = 10
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", s)
	parent.add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	p.add_child(vb)
	return vb


func _page_box(parent: Node) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(sc)
	var mg := MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mg.add_theme_constant_override("margin_right", 14)
	sc.add_child(mg)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	mg.add_child(vb)
	return vb


# ---------------- Sons d'interface ----------------

var _sfx := {}
var _sfx_player: AudioStreamPlayer


func _make_sfx(kind: String) -> AudioStreamWAV:
	var rate := 44100
	var dur := {"hover": 0.035, "click": 0.09, "whoosh": 0.35}[kind] as float
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	var seed := 1234
	for i in n:
		var t := float(i) / rate
		var env := pow(1.0 - float(i) / n, 2.0)
		var v := 0.0
		match kind:
			"hover":
				ph += TAU * 2400.0 / rate
				v = sin(ph) * env * 0.12
			"click":
				ph += TAU * lerpf(1800.0, 600.0, t / dur) / rate
				v = (sin(ph) * 0.6 + (1.0 if sin(ph * 0.5) > 0 else -1.0) * 0.1) * env * 0.35
			"whoosh":
				seed = (seed * 1103515245 + 12345) & 0x7fffffff
				var noise := float(seed) / 0x7fffffff * 2.0 - 1.0
				var e2 := sin(PI * float(i) / n)
				v = noise * e2 * e2 * 0.18
		data.encode_s16(i * 2, int(clampf(v, -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w


func sfx(kind: String) -> void:
	if not _sfx_player:
		_sfx_player = AudioStreamPlayer.new()
		_sfx_player.max_polyphony = 4
		_sfx_player.volume_db = -6.0
		add_child(_sfx_player)
	if not _sfx.has(kind):
		_sfx[kind] = _make_sfx(kind)
	_sfx_player.stream = _sfx[kind]
	_sfx_player.play()


## Branche les sons sur tous les boutons d'un ecran
func _wire(n: Node) -> void:
	for c in n.get_children():
		if c is Button and c.tooltip_text == "":
			c.tooltip_text = UITheme.tip(c.text)
		if c is BaseButton and not c.has_meta("wired"):
			c.set_meta("wired", true)
			c.mouse_entered.connect(sfx.bind("hover"))
			c.pressed.connect(sfx.bind("click"))
		_wire(c)


# ---------------- Ecrans ----------------

const TIPS := [
	"Cale les kicks des deux decks avant de monter le fader : une transition propre rapporte gros.",
	"Coupe les basses (EQ LOW) du morceau entrant, puis échange-les au moment du drop.",
	"Le public sent le drop : prépare un build-up, coupe les basses, puis relâche-les.",
	"La fatigue baisse ta performance : repose-toi ou voyage dans un meilleur véhicule.",
	"Change de caméra avec V. Le mode Réalisateur fait les plans automatiquement.",
	"Les hot cues (1-4 / 7-0) et les boucles (F1-F8) sauvent un mix raté.",
	"Les grands festivals n'ont lieu qu'à certains jours de l'année : surveille l'agenda.",
]


func _show_loading() -> void:
	_clear()
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(c)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size.x = 720
	vb.add_theme_constant_override("separation", 14)
	c.add_child(vb)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/wordmark.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(720, 122)
	vb.add_child(logo)
	var sub := _label("HARDTECHNO  ·  DJ CAREER", vb, 18)
	sub.theme_type_variation = "Caption"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sp := Control.new()
	sp.custom_minimum_size.y = 30
	vb.add_child(sp)
	loading_bar = ProgressBar.new()
	loading_bar.custom_minimum_size.y = 6
	loading_bar.show_percentage = false
	vb.add_child(loading_bar)
	loading_lbl = _label("", vb, 14)
	loading_lbl.theme_type_variation = "Caption"
	var tip := _label("ASTUCE  —  " + TIPS[randi() % TIPS.size()], vb, 15)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_color_override("font_color", UITheme.MUTED)


var pending_events: Array = []
var studio_sel := {}


func _act(r: String) -> void:
	Game.save_game()
	if r != "":
		_popup(r)
	_show_menu()


## Fenetre de message : largeur fixe, texte a la ligne, defile si trop long
func _popup(text: String) -> void:
	var ov := ColorRect.new()
	ov.color = Color(0, 0, 0, 0.6)
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(ov)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(cc)
	var card := _card(cc, ACCENT)
	card.custom_minimum_size.x = 700
	var lines := text.split("\n")
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size.y = clampf(lines.size() * 26.0 + 10.0, 40.0, 480.0)
	card.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vb)
	for l in lines:
		var lb := _label(l, vb, 15)
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var b := _btn("OK", func(): ov.queue_free(), card)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size.x = 160
	_wire(ov)


func _events(ev: Array) -> void:
	Game.save_game()
	_show_menu()
	if ev.size() > 0:
		_popup("\n".join(_condense(ev)))


func _header(root: Node) -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 30)
	root.add_child(head)
	var cr := Game.cr
	var who := VBoxContainer.new()
	who.add_theme_constant_override("separation", -6)
	head.add_child(who)
	var nm := _title(Game.dj_name, 40, who, Color.WHITE)
	nm.add_theme_font_override("font", UITheme.font("head"))
	var where := _label("JOUR %d  ·  %s  ·  %s" % [cr.day, Career.season_name().to_upper(), Career.city(cr.city).name.to_upper()], who, 15)
	where.add_theme_font_override("font", UITheme.font("semi"))
	where.add_theme_color_override("font_color", ACCENT)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var sc := UITheme.stat_chip("weather", Career.season_name(), "Saison")
	sc.tooltip_text = Career.season_info()
	head.add_child(sc)
	head.add_child(UITheme.stat_chip("euro", _fmt(Game.money) + " €", "Argent", UITheme.GOLD))
	head.add_child(UITheme.stat_chip("rank", "#%d" % Career.world_rank(), "Top mondial"))
	head.add_child(UITheme.stat_chip("fame", str(Game.reputation), "Réputation"))
	head.add_child(UITheme.stat_chip("fans", _fmt(cr.fans), "Fans"))
	var fat := int(cr.fatigue)
	head.add_child(UITheme.stat_chip("fatigue", ("BURN-OUT %d j" % cr.burnout) if cr.burnout > 0 else "%d %%" % fat, "Fatigue",
		UITheme.LIVE if fat >= 70 or cr.burnout > 0 else UITheme.TEXT))


func _fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = " " + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


const PAGES := [
	["Agenda", "agenda"], ["Carte du monde", "map"], ["Équipe et vie", "team"], ["Studio", "studio"],
	["Célébrité", "fame"], ["Réseaux", "live"], ["Messages", "mic"], ["DJ et collabs", "crowd"], ["Business", "business"], ["Investissements", "euro"], ["Matériel", "gear"], ["Style", "style"],
	["Compétences", "skills"], ["Succès", "trophy"], ["Mode libre", "free"], ["Musique", "music"], ["Options", "settings"],
]


func _show_menu() -> void:
	_start_demo()
	_clear()
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 0)
	screen.add_child(row)
	# --- Barre laterale
	var side := PanelContainer.new()
	var ss := UITheme.sb(Color(0.025, 0.027, 0.034, 0.92), UITheme.LINE, 0, 0)
	ss.border_width_right = 1
	ss.content_margin_left = 0
	ss.content_margin_right = 0
	ss.content_margin_top = 22
	ss.content_margin_bottom = 18
	side.add_theme_stylebox_override("panel", ss)
	side.custom_minimum_size.x = 264
	row.add_child(side)
	var nav_sc := ScrollContainer.new()
	nav_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	nav_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	side.add_child(nav_sc)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 1)
	nav.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav_sc.add_child(nav)
	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 22)
	lm.add_theme_constant_override("margin_right", 22)
	lm.add_theme_constant_override("margin_bottom", 18)
	nav.add_child(lm)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/wordmark.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.custom_minimum_size = Vector2(218, 37)
	lm.add_child(logo)
	var grp := ButtonGroup.new()
	tab = clampi(tab, 0, PAGES.size() - 1)
	for i in PAGES.size():
		var b := Button.new()
		b.theme_type_variation = "NavButton"
		b.text = "  " + PAGES[i][0].to_upper()
		if PAGES[i][1] == "mic" and Career.unread() > 0:
			b.text += "  (%d)" % Career.unread()
			b.add_theme_color_override("font_color", UITheme.GOLD)
		b.icon = Icons.tex(PAGES[i][1], 20)
		b.toggle_mode = true
		b.button_group = grp
		b.button_pressed = i == tab
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_open_page.bind(i))
		nav.add_child(b)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(fill)
	for f in [["Tutoriel", "tutorial", _start.bind(Game.VENUES[0], "tutorial")], ["Nouvelle carrière", "new", _confirm_reset], ["Quitter", "exit", func(): get_tree().quit()]]:
		var b := Button.new()
		b.theme_type_variation = "NavButton"
		b.text = "  " + f[0]
		b.icon = Icons.tex(f[1], 18)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(f[2])
		nav.add_child(b)
	# --- Contenu
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	row.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)
	_header(root)
	var rule := ColorRect.new()
	rule.color = UITheme.LINE
	rule.custom_minimum_size.y = 1
	root.add_child(rule)
	page_host = VBoxContainer.new()
	page_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(page_host)
	_fill_page(false)
	_wire(screen)


var page_host: VBoxContainer


## Les longs textes passent a la ligne au lieu de deborder de l'ecran
func _fit_labels(n: Node) -> void:
	for c in n.get_children():
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var par := c.get_parent()
			if par is VBoxContainer or (par is HBoxContainer and c.size_flags_horizontal & Control.SIZE_EXPAND):
				c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				c.custom_minimum_size.x = maxf(c.custom_minimum_size.x, 60.0)
		_fit_labels(c)


func _open_page(i: int) -> void:
	if i == tab:
		return
	tab = i
	_fill_page(true)


func _fill_page(anim: bool) -> void:
	for c in page_host.get_children():
		c.queue_free()
	var t := _title(PAGES[tab][0], 34, page_host, Color.WHITE)
	t.add_theme_font_override("font", UITheme.font("head"))
	match tab:
		1:
			var mp := WorldMap.new()
			mp.size_flags_vertical = Control.SIZE_EXPAND_FILL
			page_host.add_child(mp)
		_:
			var p := _page_box(page_host)
			match tab:
				0: _page_agenda(p)
				2: _page_life(p)
				3: _page_studio(p)
				4: _page_fame(p)
				5: _page_social(p)
				6: _page_inbox(p)
				7: _page_djs(p)
				8:
					_page_business(p)
					_page_label_party(p)
				9: _page_invest(p)
				10: _page_shop(p)
				11: _page_style(p)
				12: _page_skills(p)
				13: _page_achievements(p)
				14: _page_free(p)
				15: _page_music(p)
				16: _page_options(p)
	_wire(page_host)
	_fit_labels(page_host)
	if anim:
		page_host.modulate.a = 0.0
		var tw := create_tween().set_parallel()
		tw.tween_property(page_host, "modulate:a", 1.0, 0.22)
		page_host.position.x += 24
		tw.tween_property(page_host, "position:x", page_host.position.x - 24, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		sfx("whoosh")


# ---------------- Agenda ----------------

func _page_agenda(p: VBoxContainer) -> void:
	var cr := Game.cr
	var act := HBoxContainer.new()
	p.add_child(act)
	_btn("Se reposer 1 jour", func(): _events(Career.advance_day(true)), act)
	_btn("Se reposer 3 jours", func():
		var ev := []
		for k in 3:
			ev.append_array(Career.advance_day(true))
		_events(ev), act)
	_btn("Avancer d'une semaine", func():
		var ev := []
		for k in 7:
			ev.append_array(Career.advance_day(true))
		_events(ev), act)
	var fb := ProgressBar.new()
	fb.value = cr.fatigue
	fb.custom_minimum_size = Vector2(240, 18)
	fb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.3, 1, 0.4).lerp(Color(1, 0.2, 0.1), cr.fatigue / 100.0)
	fb.add_theme_stylebox_override("fill", fs)
	_label("   Fatigue", act)
	act.add_child(fb)

	_title("TES DATES", 22, p, Color.WHITE)
	if cr.bookings.is_empty():
		_label("Aucune date. Accepte une offre ci-dessous.", p, 14)
	for k in cr.bookings.size():
		var b: Dictionary = cr.bookings[k]
		var v := Career.venue_by_id(b.venue)
		var ct := Career.city(b.city)
		var card := _card(p, Color(1, 0.4, 0.4) if not b.battle.is_empty() else v.color)
		var tag := ""
		if not b.battle.is_empty():
			tag = "BATTLE vs %s  -  " % b.battle.name
		elif b.has("special"):
			tag = b.special.to_upper() + "  -  "
		elif b.has("party"):
			tag = "TA SOIRÉE (%d EUR l'entrée)  -  " % b.party.price
		if b.has("b2b"):
			tag = "B2B avec %s  -  " % b.b2b + tag
		if b.has("tour"):
			tag = "TOURNÉE  -  " + tag
		if b.get("marathon", false):
			tag = "SET MARATHON (23 h - 7 h)  -  " + tag
		if b.get("secret", false):
			tag = "SET SECRET  -  " + tag
		if b.has("closing"):
			tag = "CLOSING B2B à %d avec %s  -  " % [b.closing.size() + 1, ", ".join(b.closing)] + tag
		_title(tag + "J%d  -  %s, %s" % [b.day, v.name, ct.name], 19, card, v.color)
		var plan := Career.travel_plan(cr.city, b.city)
		_label("Cachet de base %d EUR  -  %d personnes  -  goût du public : %s  -  voyage : %s (%d km, %d j, +%d fatigue, %d EUR)" % [b.fee, v.crowd + v.far, Career.TASTE_NAMES[ct.taste], plan.how, int(plan.km), plan.days, int(plan.fatigue), plan.cost], card, 13)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		if k == 0:
			_btn("Partir et jouer", _go.bind(b), hb)
		if v.has("event_day") or b.get("secret", false):
			_btn("Voir l'affiche", _show_poster.bind(v, b.get("secret", false), b.day), hb)
		_btn("Annuler (-5 réputation)", func():
			cr.bookings.erase(b)
			Game.reputation = maxi(0, Game.reputation - 5)
			_act(""), hb)

	var toff: Dictionary = cr.get("tour_offer", {})
	if not toff.is_empty():
		var tc := _card(p, UITheme.GOLD)
		_title("TOURNÉE PROPOSÉE : " + toff.name, 22, tc, UITheme.GOLD)
		var where := []
		for d in toff.dates:
			where.append("J%d %s" % [d.day, Career.city(d.city).name])
		var tl := _label("10 dates, une tous les 2 jours : " + ", ".join(where) + ". Chaque date jouée d'affilée augmente le bonus de série (+6 %% par date). Tournée sans faute = gros bonus de réputation. Attention à la fatigue !", tc, 13)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD
		var th := HBoxContainer.new()
		tc.add_child(th)
		_btn("Accepter la tournée", func(): _act(Career.accept_tour()), th)
		_btn("Refuser", func(): _act(Career.decline_tour()), th)
	var trn: Dictionary = cr.get("tour", {})
	if not trn.is_empty():
		_label("Tournée en cours : %s  -  %d/%d dates  -  série x%d" % [trn.name, trn.played, trn.total, trn.streak], p, 15).add_theme_color_override("font_color", UITheme.GOLD)
	_label("Saison : " + Career.season_info(), p, 13).add_theme_color_override("font_color", UITheme.MUTED)
	_title("OFFRES (%s)" % Career.MANAGERS[cr.manager].name, 22, p, Color.WHITE)
	if cr.offers.is_empty():
		_label("Pas d'offre pour l'instant : de nouvelles arrivent chaque semaine.", p, 14)
	for o in cr.offers:
		var v := Career.venue_by_id(o.venue)
		var ct := Career.city(o.city)
		var card := _card(p, v.color)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(vb)
		_label(("SET SECRET (Invité surprise) - " if o.get("secret", false) else "") + ("SET MARATHON 8 h - " if o.get("marathon", false) else "") + ("CLOSING B2B à %d (%s) - " % [o.closing.size() + 1, ", ".join(o.closing)] if o.has("closing") else "") + ("B2B DE PRESTIGE avec la star %s - " % o.b2b if o.get("star", false) else ("B2B avec %s - " % o.b2b if o.has("b2b") else "")) + ("BATTLE vs %s - " % o.battle.name if not o.battle.is_empty() else "") + (o.special.to_upper() + " - " if o.has("special") else "") + "J%d  -  %s, %s (%s)" % [o.day, v.name, ct.name, ct.country], vb, 17)
		_label("%d EUR  -  %d personnes  -  goût : %s%s" % [o.fee, v.crowd + v.far, Career.TASTE_NAMES[ct.taste], "  -  plein air" if v.outdoor else ""], vb, 13)
		if v.has("event_day") or o.get("secret", false):
			_btn("Affiche", _show_poster.bind(v, o.get("secret", false), o.day), hb)
		_btn("Accepter", func(): _act(Career.accept(o)), hb)

	_title("JOURNAL", 22, p, Color.WHITE)
	for l in cr.log.slice(0, 10):
		_label(l, p, 13)


## Ecran d'histoire plein ecran (moments uniques)
func _story(title: String, text: String, choices: Array, done: Callable) -> void:
	_clear()
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(c)
	var card := _card(c, UITheme.GOLD)
	card.custom_minimum_size.x = 820
	var cap := _label("MOMENT UNIQUE", card, 14)
	cap.theme_type_variation = "Caption"
	_title(title, 40, card, UITheme.GOLD)
	var tx := _label(text, card, 19)
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD
	tx.visible_ratio = 0.0
	create_tween().tween_property(tx, "visible_ratio", 1.0, maxf(text.length() / 60.0, 1.0))
	var sp := Control.new()
	sp.custom_minimum_size.y = 12
	card.add_child(sp)
	for ch in choices:
		var b := _btn(ch[0], func(): done.call(ch[1]), card)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_wire(screen)
	sfx("whoosh")


func _show_poster(v: Dictionary, secret: bool, day: int) -> void:
	var ov := ColorRect.new()
	ov.color = Color(0, 0, 0, 0.8)
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(ov)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(cc)
	var vb := VBoxContainer.new()
	cc.add_child(vb)
	vb.add_child(FestPoster.make(v, secret, day))
	var b := _btn("Fermer", func(): ov.queue_free(), vb)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ov.modulate.a = 0.0
	ov.create_tween().tween_property(ov, "modulate:a", 1.0, 0.2)
	sfx("whoosh")


func _go(b: Dictionary) -> void:
	Career.tag_moments(b)
	if Career.needs_door(b):
		_stop_demo()
		var mo: Dictionary = Career.MOMENTS.berghain_door
		_story(mo.title, mo.intro, mo.choices, func(kind):
			var r := Career.door_choice(kind)
			_story(mo.title, r.text, [["Entrer dans le club", "go"]], func(_k):
				b.door_prep = r.prep
				_go2(b)))
		return
	if b.has("moment") and Career.MOMENTS.has(b.moment):
		_stop_demo()
		var mo2: Dictionary = Career.MOMENTS[b.moment]
		_story(mo2.title, mo2.intro, mo2.choices, func(_k): _go2(b))
		return
	_go2(b)


func _go2(b: Dictionary) -> void:
	var ctx := Career.go_to_booking(b)
	if ctx.has("error"):
		Game.save_game()
		_show_menu()
		_popup(ctx.error)
		return
	pending_events = ctx.events
	Game.save_game()
	_stop_demo()
	if screen:
		screen.queue_free()
		screen = null
	var bs := Backstage.new()
	bs.setup(ctx)
	add_child(bs)
	bs.go.connect(func(c):
		bs.queue_free()
		_start(c.venue, "career", c))


# ---------------- Equipe et vie ----------------

func _page_life(p: VBoxContainer) -> void:
	var cr := Game.cr
	_title("SANTÉ ET HYGIÈNE DE VIE", 22, p, Color.WHITE)
	var hl := Career.health()
	var hc := _card(p, Color(0.3, 1, 0.6))
	var bars := HBoxContainer.new()
	bars.add_theme_constant_override("separation", 24)
	hc.add_child(bars)
	for it in [["Sommeil", hl.sleep], ["Alimentation", hl.food], ["Forme", hl.fitness], ["SANTÉ", Career.health_score()]]:
		var vb := VBoxContainer.new()
		vb.custom_minimum_size.x = 170
		bars.add_child(vb)
		_label("%s  %d" % [it[0], int(it[1])], vb, 14)
		var pb := ProgressBar.new()
		pb.value = it[1]
		pb.show_percentage = false
		pb.custom_minimum_size.y = 8
		vb.add_child(pb)
	_label("La santé joue sur ton énergie en set (jusqu'à +5 %% ou -15 %%), sur la récupération et sur la fatigue des sets marathon.", hc, 13)
	var ha := HBoxContainer.new()
	hc.add_child(ha)
	_btn("Dormir une grosse nuit (1 jour)", func(): _act(Career.health_action("sleep")), ha)
	_btn("Séance de sport", func(): _act(Career.health_action("sport")), ha)
	_btn(("Résilier" if hl.gym else "Prendre") + " la salle de sport (35 EUR/sem.)", func(): _act(Career.health_action("gym")), ha)
	var hd := HBoxContainer.new()
	hc.add_child(hd)
	_label("Régime :", hd, 14)
	for k in Career.DIETS:
		var b := _btn("%s (%d EUR/j)" % [Career.DIETS[k].name, Career.DIETS[k].cost], func(): _act(Career.health_action(k)), hd)
		b.disabled = hl.diet == k
	_title("MANAGER", 22, p, Color.WHITE)
	for i in Career.MANAGERS.size():
		var m: Dictionary = Career.MANAGERS[i]
		var card := _card(p, ACCENT if cr.manager == i else Color(0.3, 0.3, 0.35))
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  prend %d %%  -  %d offres/semaine  -  cachets x%.2f%s" % [m.name, int(m.cut * 100), m.offers, m.fee, "  -  villes débloquées plus tôt" if i == 3 else ""], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if cr.manager == i:
			_label("ACTUEL", hb).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
		elif i > 0:
			_btn("Signer (%d EUR, réputation %d)" % [m.sign, m.fame], func(): _act(Career.hire_manager(i)), hb)
	_title("ÉQUIPE (salaire par semaine)", 22, p, Color.WHITE)
	for t in Career.TEAM:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  %s  -  %d EUR/sem." % [t.name, t.desc, t.salary], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if Career.has_team(t.id):
			_btn("Renvoyer", func(): _act(Career.hire(t, false)), hb)
		else:
			_btn("Embaucher (réputation %d)" % t.fame, func(): _act(Career.hire(t, true)), hb)
	_title("VÉHICULES", 22, p, Color.WHITE)
	_label("Sans véhicule : train en Europe, vol commercial ailleurs (très fatigant). Le meilleur véhicule possédé est utilisé automatiquement.", p, 13)
	for v in Career.VEHICLES:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  fatigue x%.2f  -  %s  -  %.2f EUR/km" % [v.name, v.fatigue, "route uniquement (même continent)" if v.land else "partout dans le monde", v.cost_km], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if v.id in cr.vehicles:
			_label("POSSÉDÉ", hb).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
		else:
			if Career.rented(v.id):
				_label("LOUÉ jusqu'au J%d" % cr.rentals[v.id], hb).add_theme_color_override("font_color", UITheme.GOLD)
			else:
				_btn("Louer %d j (%d EUR)" % [Career.RENT_DAYS, Career.rent_price(v)], func(): _act(Career.rent_vehicle(v)), hb, Game.money < Career.rent_price(v))
			_btn("Acheter %d EUR" % v.price, func(): _act(Career.buy_vehicle(v)), hb, Game.money < v.price)
	_title("LOGEMENT", 22, p, Color.WHITE)
	for h in Career.HOUSING:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  récupère %d fatigue/jour  -  %s %d EUR/sem.%s" % [h.name, h.rest, "charges" if h.has("buy") else "loyer", h.rent, ("  -  home-studio : sorties +%d %%" % int(h.studio * 100)) if h.studio > 0 else ""], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if cr.housing == h.id:
			_label("ACTUEL", hb).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
		elif h.has("buy") and not Career.owns_house(h.id):
			_btn("Acheter %s EUR" % _fmt(h.buy), func(): _act(Career.move_house(h)), hb, Game.money < h.buy)
		elif h.has("buy"):
			_btn("Y habiter (à toi)", func(): _act(Career.move_house(h)), hb)
		else:
			_btn("Emménager (caution %d EUR)" % (h.rent * 2), func(): _act(Career.move_house(h)), hb)


# ---------------- Studio ----------------

var prod := {"title": "", "bpm": 155.0, "kick": "kick_rawstyle", "drive": 8.0, "root": 46.0, "lead": "acid", "rumble": "roll",
	"hats": "classic", "clap": "clap_dist", "perc": "metal", "crash": true, "kick_pat": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0],
	"sec": [4, 8, 2, 8], "seed": 1}
var prod_player: AudioStreamPlayer
var prod_wav: AudioStreamWAV


func _prod_section(p: VBoxContainer) -> void:
	var cr := Game.cr
	_title("PRODUIRE UN MORCEAU", 22, p, Color.WHITE)
	_label("Compose ton propre track hardtechno avec de vrais samples (kicks, claps, hats en CC0). Il est enregistré dans ton dossier musique : tu peux le jouer en set et le sortir.", p, 13).autowrap_mode = TextServer.AUTOWRAP_WORD
	var rq: Dictionary = cr.get("remix_req", {})
	var as_remix := CheckBox.new()
	if not rq.is_empty():
		var rc := _card(p, UITheme.GOLD)
		_title("DEMANDE DE REMIX : « %s » de %s" % [rq.title, rq.from], 18, rc, UITheme.GOLD)
		_label("Il veut un lead %s autour de %d BPM. Payé jusqu'à %d EUR selon la qualité. À livrer avant le J%d." % [Career.TASTE_NAMES.get(rq.want.lead, rq.want.lead), int(rq.want.bpm), int(rq.fee * 1.6), rq.deadline], rc, 13)
		as_remix.text = "Ce morceau est le remix pour %s" % rq.from
		as_remix.button_pressed = true
		rc.add_child(as_remix)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	p.add_child(grid)
	var opt := func(lbl: String, items: Dictionary, key: String) -> void:
		_label(lbl, grid)
		var ob := OptionButton.new()
		var keys := items.keys()
		for k in keys:
			ob.add_item(items[k])
		ob.selected = maxi(keys.find(prod[key]), 0)
		ob.item_selected.connect(func(i): prod[key] = keys[i])
		grid.add_child(ob)
	var kicks := Synth.SAMPLES.duplicate()
	kicks["synth_punch"] = "Kick synthé punch"
	kicks["synth_hard"] = "Kick synthé hard"
	kicks["synth_distorted"] = "Kick synthé distordu"
	opt.call("Kick", kicks, "kick")
	opt.call("Lead", {"acid": "Acid 303", "hoover": "Hoover", "screech": "Screech", "none": "Aucun (industriel)"}, "lead")
	opt.call("Basse", {"roll": "Rumble roulant", "offbeat": "Contretemps", "off": "Aucune"}, "rumble")
	opt.call("Hats", {"classic": "Open hat", "busy": "Hats serrés", "off": "Aucun"}, "hats")
	opt.call("Clap", Synth.CLAPS, "clap")
	opt.call("Percussions", Synth.PERCS, "perc")
	opt.call("Tonalité", {46.0: "La# (sombre)", 49.0: "Do#", 52.0: "Mi", 43.0: "Fa (très grave)"}, "root")
	var spin := func(lbl: String, key: String, mn: float, mx: float, st: float, idx := -1) -> void:
		_label(lbl, grid)
		var sb := SpinBox.new()
		sb.min_value = mn
		sb.max_value = mx
		sb.step = st
		sb.value = prod[key] if idx < 0 else prod[key][idx]
		sb.value_changed.connect(func(v):
			if idx < 0:
				prod[key] = v
			else:
				prod[key][idx] = int(v))
		grid.add_child(sb)
	spin.call("BPM", "bpm", 140, 175, 1)
	spin.call("Distorsion du kick", "drive", 1, 14, 0.5)
	spin.call("Intro (mesures)", "sec", 0, 16, 1, 0)
	spin.call("Partie principale", "sec", 2, 24, 1, 1)
	spin.call("Breakdown", "sec", 0, 8, 1, 2)
	spin.call("Drop", "sec", 2, 24, 1, 3)
	var cb := CheckBox.new()
	cb.text = "Crash au drop"
	cb.button_pressed = prod.crash
	cb.toggled.connect(func(on): prod.crash = on)
	grid.add_child(cb)
	_label("SÉQUENCE DU KICK (16 pas)", p, 14)
	var steps := HBoxContainer.new()
	p.add_child(steps)
	for i in 16:
		var b := Button.new()
		b.toggle_mode = true
		b.button_pressed = prod.kick_pat[i] == 1
		b.text = str(i + 1)
		b.custom_minimum_size = Vector2(38, 34)
		if i % 4 == 0:
			b.add_theme_color_override("font_color", ACCENT)
		b.toggled.connect(func(on): prod.kick_pat[i] = 1 if on else 0)
		steps.add_child(b)
	var hb := HBoxContainer.new()
	p.add_child(hb)
	var tl := LineEdit.new()
	tl.placeholder_text = "Titre du morceau"
	tl.text = prod.title
	tl.custom_minimum_size.x = 260
	tl.text_changed.connect(func(tx): prod.title = tx)
	hb.add_child(tl)
	var info := _label("", hb, 14)
	_btn("Écouter", func():
		prod.seed = randi()
		prod_wav = Synth.render_custom(prod)
		if not prod_player:
			prod_player = AudioStreamPlayer.new()
			add_child(prod_player)
		_stop_demo_music()
		prod_player.stream = prod_wav
		prod_player.play()
		var q := Synth.quality(prod, rq.want if as_remix.button_pressed and not rq.is_empty() else {}) + Career.producer_bonus()
		info.text = "  Note estimée : %d/100" % mini(q, 100), hb)
	_btn("Stop", func():
		if prod_player:
			prod_player.stop(), hb)
	_btn("Enregistrer le morceau", func():
		if not prod_wav:
			prod.seed = randi()
			prod_wav = Synth.render_custom(prod)
		if prod_player:
			prod_player.stop()
		var ttl: String = prod.title.strip_edges()
		if ttl == "":
			ttl = "Track %d" % (randi() % 1000)
		var remix: bool = as_remix.button_pressed and not rq.is_empty()
		if remix:
			ttl = "%s (%s Remix)" % [rq.title, Game.dj_name]
		var q := mini(Synth.quality(prod, rq.want if remix else {}) + Career.producer_bonus(), 100)
		Game.add_production(ttl, prod, prod_wav)
		prod_wav = null
		var msg := "« %s » enregistré dans ton dossier musique (note %d/100). Tu peux le jouer et le sortir." % [ttl, q]
		if remix:
			msg += "\n" + Career.deliver_remix(q)
		_act(msg), hb)


func _stop_demo_music() -> void:
	demo_music.stop()


func _page_studio(p: VBoxContainer) -> void:
	var cr := Game.cr
	_prod_section(p)
	_title("SORTIR TES MORCEAUX", 22, p, Color.WHITE)
	_label("Tes fichiers du dossier musique deviennent les morceaux de %s. Une fois sortis, ils rapportent des écoutes, des fans et de l'argent, et la foule les reconnaît en set (+25 %% d'énergie)." % Game.dj_name, p, 13)
	var mine := Game.tracks.filter(func(t): return not t.gen)
	if mine.is_empty():
		_label("Aucun fichier dans le dossier musique.", p)
		return
	var grid := GridContainer.new()
	grid.columns = 2
	p.add_child(grid)
	for t in mine:
		var cb := CheckBox.new()
		cb.text = t.name + ("   (déjà sorti)" if Career.is_released(t.name) else "")
		cb.disabled = Career.is_released(t.name)
		cb.button_pressed = studio_sel.get(t.name, false)
		cb.toggled.connect(func(on): studio_sel[t.name] = on)
		cb.custom_minimum_size.x = 620
		grid.add_child(cb)
	var hb := HBoxContainer.new()
	p.add_child(hb)
	var title := LineEdit.new()
	title.placeholder_text = "Titre de la sortie"
	title.custom_minimum_size.x = 320
	hb.add_child(title)
	for k in Career.RELEASE_TYPES:
		var rt: Dictionary = Career.RELEASE_TYPES[k]
		_btn("Sortir en %s (%d+ titre(s), %d EUR)" % [rt.name, rt.tracks, rt.cost], func():
			var sel := []
			for n in studio_sel:
				if studio_sel[n]:
					sel.append(n)
			var ttl := title.text.strip_edges()
			if ttl == "":
				ttl = sel[0] if sel.size() > 0 else "Sans titre"
			var r := Career.release(k, sel, ttl)
			if r == "":
				studio_sel.clear()
			_act(r), hb)
	_title("TES SORTIES", 22, p, Color.WHITE)
	for r in cr.releases:
		_label("%s « %s » (J%d)  -  %d titre(s)  -  %d écoutes" % [Career.RELEASE_TYPES.get(r.kind, {"name": "Collab"}).name, r.title, r.day, r.tracks.size(), r.streams], p, 14)


# ---------------- Reseaux sociaux ----------------

func _page_social(p: VBoxContainer) -> void:
	var so := Career.social()
	var cr := Game.cr
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 30)
	p.add_child(top)
	top.add_child(UITheme.stat_chip("fans", Career._k(so.followers), "Abonnés", Color(1, 0.5, 0.8)))
	top.add_child(UITheme.stat_chip("live", str(so.posts.size()), "Posts récents"))
	_label("Un post par jour. Les clips de tes sets (enregistrés après chaque date) cartonnent si le set était bon et plein de drops. Les posts provocateurs peuvent exploser... ou te coûter de la réputation.", p, 13).autowrap_mode = TextServer.AUTOWRAP_WORD
	var done_today: bool = so.last_day == cr.day
	_title("TES CLIPS", 22, p, Color.WHITE)
	if so.clips.is_empty():
		_label("Pas encore de clip : joue une date en carrière.", p, 14)
	for i in so.clips.size():
		var cl: Dictionary = so.clips[i]
		var card := _card(p, ACCENT if not cl.posted else Color(0.3, 0.3, 0.35))
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("Set à %s (J%d)  -  énergie %d %%  -  %d drops%s" % [cl.venue, cl.day, int(cl.q), cl.drops, "  -  posté" if cl.posted else ""], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if not cl.posted:
			_btn("Poster le clip", func(): _act(Career.post("clip", i)), hb, done_today)
	_title("AUTRES POSTS", 22, p, Color.WHITE)
	var hb2 := HBoxContainer.new()
	p.add_child(hb2)
	for k in ["studio", "date", "fun", "clash"]:
		_btn(Career.POST_TYPES[k].name, func(): _act(Career.post(k)), hb2, done_today)
	_title("FIL D'ACTUALITÉ", 22, p, Color.WHITE)
	for po in so.posts:
		_label("J%d  ·  %s" % [po.day, po.text], p, 13)


# ---------------- Messages ----------------

func _page_inbox(p: VBoxContainer) -> void:
	var box: Array = Game.cr.get("inbox", [])
	if box.is_empty():
		_label("Aucun message pour l'instant. Les autres DJ t'écrivent au fil des jours (plus tu as d'amis, plus ils écrivent).", p, 14)
		return
	for m in box:
		var x := Career.rival_by_name(m.from)
		var r := Career.rel(x)
		var col := UITheme.LIVE if r <= -40 else (Color(0.3, 1, 0.5) if r >= 20 else Color(0.5, 0.55, 0.65))
		if x.is_empty():
			col = Color(1, 0.5, 0.8)
		var card := _card(p, col if not m.read else Color(0.25, 0.25, 0.3))
		var head := _label("%s  ·  J%d  ·  %s%s" % [m.from, m.day, "FAN" if x.is_empty() else Career.rel_name(r), "" if m.read else "  ·  NOUVEAU"], card, 13)
		head.add_theme_color_override("font_color", col)
		var tx := _label("« %s »" % m.text, card, 16)
		tx.autowrap_mode = TextServer.AUTOWRAP_WORD
		if m.done != "":
			_label("Ta réponse : " + m.done, card, 13).add_theme_color_override("font_color", UITheme.MUTED)
		else:
			var hb := HBoxContainer.new()
			card.add_child(hb)
			for a in m.actions:
				_btn(a.label, func(): _act(Career.answer_msg(m, a)), hb)
	for m in box:
		if m.actions.is_empty():
			m.read = true


# ---------------- DJ et collabs ----------------

func _page_djs(p: VBoxContainer) -> void:
	_label("Fais-toi des amis dans le milieu : un DJ « Pote » accepte un b2b dans ta soirée, produit un morceau avec toi et te propose des dates en b2b. Les battles abîment les relations.", p, 13).autowrap_mode = TextServer.AUTOWRAP_WORD
	_title("CONTACTS", 22, p, Color.WHITE)
	var list := Career.dj_contacts()
	for x in list:
		var r := Career.rel(x)
		var col := Color(0.3, 1, 0.5) if r >= 20 else (UITheme.LIVE if r < -10 else Color(0.5, 0.5, 0.55))
		var card := _card(p, col)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		var info := _label("%s  -  réputation %d  -  niveau %d  -  %s (%+d)" % [x.name, x.fame, int(x.skill), Career.rel_name(r), r], hb, 15)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_btn("Message", func(): _act(Career.contact(x, false)), hb)
		_btn("Dîner (300 EUR)", func(): _act(Career.contact(x, true)), hb, Game.money < 300)
	_title("MORCEAU EN COLLAB", 22, p, Color.WHITE)
	var mates: Array = list.filter(func(x): return Career.rel(x) >= 20)
	var mine := Game.tracks.filter(func(t): return not t.gen and not Career.is_released(t.name))
	if mates.is_empty():
		_label("Il te faut au moins un DJ « Pote » (relation +20).", p, 14)
	elif mine.is_empty():
		_label("Tous tes morceaux sont déjà sortis : ajoute des fichiers dans le dossier musique.", p, 14)
	else:
		var hb2 := HBoxContainer.new()
		p.add_child(hb2)
		var om := OptionButton.new()
		for x in mates:
			om.add_item(x.name)
		hb2.add_child(om)
		var ot := OptionButton.new()
		for t in mine:
			ot.add_item(t.name)
		ot.custom_minimum_size.x = 360
		ot.clip_text = true
		hb2.add_child(ot)
		var tl := LineEdit.new()
		tl.placeholder_text = "Titre"
		tl.custom_minimum_size.x = 220
		hb2.add_child(tl)
		_btn("Produire et sortir (1 500 EUR)", func():
			var ttl := tl.text.strip_edges()
			if ttl == "":
				ttl = mine[ot.selected].name
			_act(Career.collab(mates[om.selected], mine[ot.selected].name, ttl)), hb2)
	_label("Les b2b se jouent à deux : ton partenaire mixe un morceau sur une platine, puis c'est ton tour sur l'autre.", p, 13)


# ---------------- Investissements ----------------

func _page_invest(p: VBoxContainer) -> void:
	var cr := Game.cr
	_title("TES INVESTISSEMENTS", 22, p, Color.WHITE)
	var mine: Array = cr.get("invest", [])
	if mine.is_empty():
		_label("Aucun pour l'instant. Les revenus tombent chaque semaine.", p, 14)
	for inv in mine:
		var card := _card(p, UITheme.GOLD)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  acheté %s EUR  -  a rapporté %+d EUR" % [inv.name, _fmt(inv.price), inv.earned], hb, 15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_btn("Revendre", func(): _act(Career.sell_invest(inv)), hb)
	_title("ACHETER", 22, p, Color.WHITE)
	for it in Career.INVEST:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  %s" % [it.name, it.desc], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_btn("Investir %s EUR" % _fmt(it.price), func(): _act(Career.buy_invest(it)), hb, Game.money < it.price)
	_title("BOURSE", 22, p, Color.WHITE)
	_label("Portefeuille d'actions : %s EUR. Ça bouge chaque semaine (entre -6 %% et +7 %%). Jeu fictif, aucun vrai argent." % _fmt(int(cr.get("stocks", 0.0))), p, 14)
	var hb3 := HBoxContainer.new()
	p.add_child(hb3)
	for amt in [5000, 25000, 100000]:
		_btn("Placer %s EUR" % _fmt(amt), func(): _act(Career.stocks_buy(amt)), hb3, Game.money < amt)
	_btn("Tout revendre", func(): _act(Career.stocks_sell()), hb3, cr.get("stocks", 0.0) <= 0.0)


# ---------------- Celebrite ----------------

func _page_fame(p: VBoxContainer) -> void:
	var cr := Game.cr
	var mo: Dictionary = cr.get("media_offer", {})
	if not mo.is_empty():
		var mc := _card(p, Color(0.3, 0.8, 1.0))
		_title("INVITATION : " + mo.name, 20, mc, Color(0.3, 0.8, 1.0))
		var mh := HBoxContainer.new()
		mc.add_child(mh)
		_btn("Accepter", func(): _act(Career.accept_media()), mh)
		_btn("Refuser", func():
			cr.media_offer = {}
			_act(""), mh)
	var fcl: Dictionary = cr.get("fanclubs", {})
	if fcl.size() > 0:
		var parts := []
		for k in fcl:
			parts.append("%s : %d" % [Career.city(k).name, fcl[k]])
		_label("Fan-clubs (bonus d'énergie dans ces villes) : " + ", ".join(parts), p, 14).add_theme_color_override("font_color", Color(1, 0.5, 0.8))
	if cr.get("nemesis", "") != "":
		_label("Ennemi juré : %s. Bats-le en battle pour en finir." % cr.nemesis, p, 15).add_theme_color_override("font_color", UITheme.LIVE)
	var aw: Array = cr.get("awards", [])
	if aw.size() > 0:
		_label("Palmarès DJ Mag : " + ", ".join(aw.map(func(a): return "année %d : #%d" % [a.year, a.rank])), p, 14).add_theme_color_override("font_color", UITheme.GOLD)
	else:
		_label("Cérémonie DJ Mag Top 100 : tous les %d jours (fin d'année). Prochaine au jour %d." % [Career.YEAR, (int((cr.day - 1) / Career.YEAR) + 1) * Career.YEAR + 1], p, 13)
	if not cr.press.is_empty():
		var card := _card(p, Color(1, 0.85, 0.2))
		_title("INTERVIEW : " + cr.press.q, 20, card, Color(1, 0.85, 0.2))
		for i in cr.press.a.size():
			_btn(cr.press.a[i][0], func(): _act(Career.answer_press(i)), card)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 30)
	p.add_child(cols)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left)
	_title("TOP 100 MONDIAL", 22, left, Color.WHITE)
	var top := Career.top100()
	for i in top.size():
		var l := _label("%d.  %s   (%d)" % [i + 1, top[i].name, top[i].fame], left, 13)
		if top[i].me:
			l.add_theme_color_override("font_color", ACCENT)
			l.add_theme_font_size_override("font_size", 16)
	if not top.any(func(x): return x.me):
		_label("...  #%d  %s" % [Career.world_rank(), Game.dj_name], left, 15).add_theme_color_override("font_color", ACCENT)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	_title("CHARTS HARDTECHNO", 22, right, Color.WHITE)
	var ch := Career.charts()
	for i in ch.size():
		var l := _label("%d.  %s" % [i + 1, ch[i].title], right, 13)
		if ch[i].me:
			l.add_theme_color_override("font_color", ACCENT)
	_title("RIVAUX PROCHES", 22, right, Color.WHITE)
	var near: Array = cr.rivals.duplicate()
	near.sort_custom(func(a, b): return absi(a.fame - Game.reputation) < absi(b.fame - Game.reputation))
	for x in near.slice(0, 6):
		_label("%s  -  réputation %d  -  niveau %d" % [x.name, x.fame, int(x.skill)], right, 13)


# ---------------- Business ----------------

func _page_business(p: VBoxContainer) -> void:
	var cr := Game.cr
	_title("SPONSORS (2 maximum)", 22, p, Color.WHITE)
	for sp in cr.sponsor_active:
		_label("ACTIF : %s  -  %d EUR/set  -  encore %d set(s)  -  énergie moyenne min. %d %%" % [sp.name, sp.pay, sp.left, sp.min], p, 14).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
	if cr.sponsor_offers.is_empty():
		_label("Aucune offre de sponsor. Elles arrivent chaque semaine avec la réputation (plus souvent avec un manager pro).", p, 13)
	for o in cr.sponsor_offers:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  %d EUR par set pendant %d sets, si énergie moyenne >= %d %%" % [o.name, o.pay, o.gigs, o.min], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_btn("Signer", func(): _act(Career.sign_sponsor(o)), hb)
	_title("MERCH  (logo %s)" % Game.dj_name.to_upper(), 22, p, Color.WHITE)
	_label("Le stock se vend après chaque set selon la foule, l'énergie et tes fans.", p, 13)
	for it in Career.MERCH:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_label("%s  -  stock %d  -  coût %d EUR, vendu %d EUR" % [it.name, cr.merch[it.id], it.cost, it.price], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for q in [20, 50, 200]:
			_btn("+%d (%d EUR)" % [q, q * it.cost], func(): _act(Career.buy_merch(it.id, q)), hb, Game.money < q * it.cost)


func _page_label_party(p: VBoxContainer) -> void:
	var cr := Game.cr
	var l := Career.label()
	_title("TON LABEL", 22, p, Color.WHITE)
	if not l.owned:
		_label("Fonde ton propre label (réputation %d, %d EUR) pour signer des DJ et toucher une part de leurs ventes." % [Career.LABEL_FAME, Career.LABEL_PRICE], p, 13)
		var hb := HBoxContainer.new()
		p.add_child(hb)
		var le := LineEdit.new()
		le.placeholder_text = Game.dj_name.to_upper() + " RECORDS"
		le.custom_minimum_size.x = 300
		hb.add_child(le)
		_btn("Fonder le label", func():
			var r := Career.found_label(le.text.strip_edges())
			if r == "":
				Game.unlock("label")
			_act(r), hb)
	else:
		_label("%s  -  %d artiste(s)  -  revenus totaux %d EUR" % [l.name, l.artists.size(), l.income], p, 16)
		for a in l.artists:
			var card := _card(p, ACCENT)
			var hb := HBoxContainer.new()
			card.add_child(hb)
			_label("%s  -  réputation %d  -  talent x%.1f  -  %d sortie(s)" % [a.name, a.fame, a.talent, a.releases], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_btn("Sortir un morceau (600 EUR)", func(): _act(Career.artist_release(a)), hb)
		_label("Talents disponibles :", p, 15)
		var pool: Array = cr.get("demos", []).duplicate()
		var rv: Array = cr.rivals.duplicate()
		rv.sort_custom(func(a, b): return a.fame < b.fame)
		for x in rv.slice(0, 4):
			pool.append({"name": x.name, "fame": x.fame, "talent": x.skill / 60.0})
		for a in pool:
			if l.artists.any(func(z): return z.name == a.name):
				continue
			var hb := HBoxContainer.new()
			p.add_child(hb)
			_label("%s  -  réputation %d  -  talent x%.1f" % [a.name, a.fame, a.get("talent", 1.0)], hb, 14).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_btn("Signer (%d EUR)" % int(a.fame * 15 + 500), func(): _act(Career.sign_artist(a)), hb)

	_title("ORGANISER TA SOIRÉE", 22, p, Color.WHITE)
	_label("Loue une salle, fixe le prix d'entrée, la sécurité et la promo. Tu joues, puis tu encaisses la billetterie et le bar.", p, 13)
	var form := GridContainer.new()
	form.columns = 2
	p.add_child(form)
	_label("Ville", form)
	var oc := OptionButton.new()
	var cities := Career.CITIES.filter(func(x): return Career.city_unlocked(x))
	for x in cities:
		oc.add_item(x.name)
	form.add_child(oc)
	_label("Salle", form)
	var ov := OptionButton.new()
	var vens := Game.VENUES.filter(func(v): return not v.has("event_day") and not v.get("center", false) and Game.reputation >= v.rep * 0.8)
	for v in vens:
		ov.add_item("%s (%d places, location ~%d EUR)" % [v.name, v.crowd + v.far, int(v.pay * 0.9)])
	form.add_child(ov)
	var mk := func(lbl: String, mn: float, mx: float, val: float, step: float) -> SpinBox:
		_label(lbl, form)
		var sb := SpinBox.new()
		sb.min_value = mn
		sb.max_value = mx
		sb.value = val
		sb.step = step
		form.add_child(sb)
		return sb
	var price: SpinBox = mk.call("Prix d'entrée (EUR)", 5, 80, 20, 1)
	var sec: SpinBox = mk.call("Agents de sécurité (150 EUR)", 0, 20, 2, 1)
	var promo: SpinBox = mk.call("Budget promo (EUR)", 0, 20000, 300, 50)
	var day: SpinBox = mk.call("Jour", cr.day + 3, cr.day + 40, cr.day + 7, 1)
	_label("DJ invité (duo / b2b)", form)
	var op := OptionButton.new()
	op.add_item("Personne (solo)")
	var mates: Array = Career.dj_contacts().filter(func(x): return Career.rel(x) >= 10)
	for x in mates:
		op.add_item("%s  (%s, cachet %d EUR)" % [x.name, Career.rel_name(Career.rel(x)), Career.b2b_fee(x)])
	form.add_child(op)
	_btn("Organiser la soirée", func():
		var partner: String = "" if op.selected <= 0 else mates[op.selected - 1].name
		_act(Career.plan_party(cities[oc.selected].id, vens[ov.selected].id, int(price.value), int(sec.value), int(promo.value), int(day.value), partner)), p)


func _page_style(p: VBoxContainer) -> void:
	var av: Dictionary = Game.avatar
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	p.add_child(row)
	# Apercu 3D
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.custom_minimum_size = Vector2(360, 460)
	row.add_child(svc)
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.transparent_bg = true
	svc.add_child(sv)
	var root := Node3D.new()
	sv.add_child(root)
	var model := DJModel.new()
	root.add_child(model)
	model.build(av, DJModel.NEON[maxi(Game.booth.col, 0)], 1)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.3, 2.6)
	root.add_child(cam)
	cam.look_at(Vector3(0, 1.05, 0))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30, 30, 0)
	root.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.5, 1.5, 1.5)
	fill.light_color = DJModel.NEON[maxi(Game.booth.col, 0)]
	fill.light_energy = 2.0
	root.add_child(fill)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.4, 0.4, 0.45)
	root.add_child(we)
	var spin := {"a": 0.0}
	root.set_process(true)
	var tm := Timer.new()
	tm.wait_time = 1.0 / 30.0
	tm.autostart = true
	root.add_child(tm)
	tm.timeout.connect(func():
		spin.a += 0.03
		var b := absf(sin(spin.a * 3.0))
		model.pose(0.033, Vector3.ZERO, spin.a, [Vector3(sin(spin.a) * -0.3, 1.0 + b * 0.1, cos(spin.a) * 0.35), Vector3(sin(spin.a + 0.6) * 0.3, 1.9 + b * 0.2, cos(spin.a) * 0.2)], b * 0.5, 0.6))
	# Options
	var opts := VBoxContainer.new()
	opts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(opts)
	_title("TON AVATAR", 22, opts, Color.WHITE)
	var f := Game.reputation
	var choice := func(lbl: String, key: String, names: Array, locks: Array) -> void:
		var hb := HBoxContainer.new()
		opts.add_child(hb)
		_label(lbl, hb).custom_minimum_size.x = 170
		for i in names.size():
			var need: int = locks[i] if i < locks.size() else 0
			var b := _btn(str(names[i]) + ("" if f >= need else " (rép. %d)" % need), func():
				av[key] = i
				_act(""), hb, f < need)
			b.toggle_mode = true
			b.button_pressed = av[key] == i
			b.add_theme_font_size_override("font_size", 12)
	var colorpick := func(lbl: String, key: String, cols: Array) -> void:
		var hb := HBoxContainer.new()
		opts.add_child(hb)
		_label(lbl, hb).custom_minimum_size.x = 170
		for i in cols.size():
			var b := Button.new()
			b.custom_minimum_size = Vector2(30, 26)
			var sb := StyleBoxFlat.new()
			sb.bg_color = cols[i]
			sb.set_border_width_all(3 if av[key] == i else 0)
			sb.border_color = Color.WHITE
			sb.set_corner_radius_all(4)
			b.add_theme_stylebox_override("normal", sb)
			b.add_theme_stylebox_override("hover", sb)
			b.pressed.connect(func():
				av[key] = i
				_act(""))
			hb.add_child(b)
	if not av.has("mask"):
		av.mask = 0
	if not av.has("outfit"):
		av.outfit = 0
	choice.call("Masque", "mask", DJModel.MASKS, [0, 20, 60, 120, 90, 200])
	choice.call("Tenue de scène", "outfit", DJModel.OUTFITS, [0, 80, 150])
	if int(av.mask) > 0:
		var mg: int = Game.cr.get("mask_gigs", 0)
		_label(("Ton masque est ta signature : le public te reconnaît partout (+15 %% de fans, sets secrets révélés plus vite)." if mg >= 8 else "Joue %d sets masqué pour qu'il devienne ta signature." % (8 - mg)), opts, 13).add_theme_color_override("font_color", UITheme.GOLD)
	choice.call("Coiffure", "hair", DJModel.HAIR_STYLES, [0, 0, 0, 50, 20, 30])
	colorpick.call("Cheveux", "hair_col", DJModel.HAIR_COLS)
	colorpick.call("Peau", "skin", DJModel.SKINS)
	choice.call("Haut", "top", DJModel.TOPS, [0, 0, 40])
	colorpick.call("Couleur du haut", "top_col", DJModel.CLOTH_COLS)
	colorpick.call("Pantalon", "pants_col", DJModel.CLOTH_COLS)
	colorpick.call("Casque", "phones", DJModel.CLOTH_COLS)
	var acc := HBoxContainer.new()
	opts.add_child(acc)
	_label("Accessoires", acc).custom_minimum_size.x = 170
	for a in [["Lunettes", "glasses", 30], ["Tatouages", "tattoo", 80], ["Chaîne en or", "chain", 150]]:
		var cb := CheckBox.new()
		cb.text = a[0] + ("" if f >= a[2] else " (rép. %d)" % a[2])
		cb.disabled = f < a[2]
		cb.button_pressed = av[a[1]]
		cb.toggled.connect(func(on):
			av[a[1]] = on
			_act(""))
		acc.add_child(cb)
	_title("TON BOOTH", 22, opts, Color.WHITE)
	var hb2 := HBoxContainer.new()
	opts.add_child(hb2)
	_label("Couleur néon", hb2).custom_minimum_size.x = 170
	var auto := _btn("Auto (salle)", func():
		Game.booth.col = -1
		_act(""), hb2)
	auto.toggle_mode = true
	auto.button_pressed = Game.booth.col < 0
	for i in DJModel.NEON.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(30, 26)
		var sb := StyleBoxFlat.new()
		sb.bg_color = DJModel.NEON[i]
		sb.set_border_width_all(3 if Game.booth.col == i else 0)
		sb.border_color = Color.WHITE
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.pressed.connect(func():
			Game.booth.col = i
			_act(""))
		hb2.add_child(b)
	for a in [["Ton logo sur le mur LED", "led_logo", "ledwall"], ["Ton nom en lasers", "laser_name", "lasers"]]:
		var cb := CheckBox.new()
		cb.text = a[0] + ("" if Game.has_gear(a[2]) else " (matériel requis)")
		cb.disabled = not Game.has_gear(a[2])
		cb.button_pressed = Game.booth.get(a[1], true)
		cb.toggled.connect(func(on):
			Game.booth[a[1]] = on
			_act(""))
		opts.add_child(cb)


func _page_skills(p: VBoxContainer) -> void:
	_title("ARBRE DE COMPÉTENCES  -  %d point(s) à dépenser" % Career.skill_points(), 22, p, Color.WHITE)
	_label("Tu gagnes 1 point par set de carrière (+1 si l'énergie moyenne dépasse 70 %).", p, 13)
	for sk in Career.SKILLS:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		var lv := Career.skill(sk.id)
		var stars := ""
		for k in Career.SKILL_MAX:
			stars += "[#]" if k < lv else "[ ]"
		_label("%s  %s  -  %s (par niveau)" % [stars, sk.name, sk.desc], hb, 15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_btn("Améliorer", func(): _act(Career.up_skill(sk.id)), hb, Career.skill_points() <= 0 or lv >= Career.SKILL_MAX)


# ---------------- Materiel, succes, libre, musique, options ----------------

func _page_shop(p: VBoxContainer) -> void:
	for it in Game.SHOP:
		var card := _card(p, ACCENT)
		var hb := HBoxContainer.new()
		card.add_child(hb)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(vb)
		_label(it.name, vb, 18)
		_label(it.desc, vb, 13)
		if Game.has_gear(it.id):
			_label("POSSÉDÉ", hb).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
		else:
			_btn("Acheter %d EUR" % it.price, func():
				Game.buy(it)
				_act(""), hb, Game.money < it.price)


func _page_achievements(p: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_child(grid)
	for id in Game.ACHIEVEMENTS:
		var got: bool = Game.unlocked.has(id)
		var l := _label(("[OK] " if got else "[  ] ") + Game.ACHIEVEMENTS[id] + (("  (" + Game.unlocked[id] + ")") if got else ""), grid, 15)
		l.custom_minimum_size.x = 500
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", Color(0.3, 1, 0.4) if got else Color(0.5, 0.5, 0.55))
	_title("CLASSEMENT PAR SALLE", 22, p, Color.WHITE)
	for v in Game.VENUES:
		var list: Array = Game.board.get(v.id, [])
		if list.is_empty():
			continue
		var card := _card(p, v.color)
		_label(v.name, card, 18)
		for k in list.size():
			_label("%d.  %.1f %%   -   %d EUR   -   %s" % [k + 1, list[k].score, list[k].pay, list[k].date], card, 14)


func _page_free(p: VBoxContainer) -> void:
	_label("Entraîne-toi dans n'importe quelle salle débloquée, sans enjeu.", p, 14)
	for v in Game.VENUES:
		var ok: bool = Game.reputation >= v.rep
		var card := _card(p, v.color if ok else Color(0.3, 0.3, 0.3))
		var hb := HBoxContainer.new()
		card.add_child(hb)
		_title(v.name, 20, hb, v.color if ok else Color(0.5, 0.5, 0.5))
		_label("   " + v.desc, hb, 13).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if ok:
			_btn("Jouer", _start.bind(v, "free"), hb)
		else:
			_label("Réputation %d requise" % v.rep, hb, 13)


func _page_music(p: VBoxContainer) -> void:
	var mp := Game.tracks.filter(func(t): return not t.gen)
	_label("%d sons générés + %d de tes fichiers" % [Game.tracks.size() - mp.size(), mp.size()], p, 16)
	_label("Dossier : " + Game.music_dir(), p, 13)
	var mb := HBoxContainer.new()
	p.add_child(mb)
	_btn("Ouvrir le dossier musique", func(): OS.shell_open(Game.music_dir()), mb)
	_btn("Recharger et analyser", func(): _load(true), mb)
	for t in Game.tracks:
		_label(("[GEN] " if t.gen else "") + t.name + "   -   %.1f BPM%s" % [t.bpm, "" if t.known else " (non détecté, utilise TAP)"], p, 14)


func _page_options(p: VBoxContainer) -> void:
	_title("NOM DE DJ", 22, p, Color.WHITE)
	var nh := HBoxContainer.new()
	p.add_child(nh)
	var le := LineEdit.new()
	le.text = Game.dj_name
	le.custom_minimum_size.x = 300
	nh.add_child(le)
	_btn("Valider", func():
		if le.text.strip_edges() != "":
			Game.dj_name = le.text.strip_edges()
		_act(""), nh)
	_title("AFFICHAGE", 22, p, Color.WHITE)
	var fh := HBoxContainer.new()
	p.add_child(fh)
	_btn("Plein écran" + (" (actif)" if Game.fullscreen else ""), func():
		if not Game.fullscreen:
			Game.toggle_fullscreen()
		_fill_page(false), fh, Game.fullscreen)
	_btn("Fenêtré" + ("" if Game.fullscreen else " (actif)"), func():
		if Game.fullscreen:
			Game.toggle_fullscreen()
		_fill_page(false), fh, not Game.fullscreen)
	_label("Raccourci : F11 ou Alt+Entrée, à tout moment (même pendant un set).", p, 13)
	_title("TAILLE DE L'INTERFACE", 22, p, Color.WHITE)
	var uh := HBoxContainer.new()
	p.add_child(uh)
	for sc in [0.8, 0.9, 1.0, 1.1]:
		_btn("%d %%%s" % [int(sc * 100), " (actuel)" if is_equal_approx(Game.ui_scale, sc) else ""], func():
			Game.ui_scale = sc
			Game.apply_window()
			Game.save_game()
			_show_menu(), uh, is_equal_approx(Game.ui_scale, sc))
	_label("Si des menus ou la table de mix dépassent de l'écran, choisis une taille plus petite.", p, 13)
	_title("QUALITÉ GRAPHIQUE", 22, p, Color.WHITE)
	var qh := HBoxContainer.new()
	p.add_child(qh)
	for k in 3:
		var b := _btn(["Bas", "Moyen", "Ultra"][k], func():
			Game.quality = k
			Game.apply_settings()
			Game.save_game()
			_stop_demo()
			_show_menu(), qh)
		b.toggle_mode = true
		b.button_pressed = Game.quality == k
	_label("Bas : pour PC modeste.  Moyen : ombres douces + brouillard volumétrique.  Ultra : reflets, éclairage indirect, ombres des projecteurs.", p, 13)
	_title("VOLUME GÉNÉRAL", 22, p, Color.WHITE)
	var vs := HSlider.new()
	vs.min_value = 0.0
	vs.max_value = 1.0
	vs.step = 0.01
	vs.value = Game.volume
	vs.custom_minimum_size.x = 400
	vs.value_changed.connect(func(v):
		Game.volume = v
		Game.apply_settings())
	vs.drag_ended.connect(func(_c): Game.save_game())
	p.add_child(vs)


func _confirm_reset() -> void:
	var d := ConfirmationDialog.new()
	d.dialog_text = "Recommencer une carrière ? (argent, réputation, matériel, équipe, sorties, succès effacés)"
	d.confirmed.connect(func():
		Game.reset_career()
		_show_menu())
	screen.add_child(d)
	d.popup_centered()


func _start(v: Dictionary, mode: String, ctx := {}) -> void:
	_stop_demo()
	if screen:
		screen.queue_free()
		screen = null
	gig = Gig.new()
	gig.setup(v, mode, ctx)
	gig.finished.connect(_on_finished)
	add_child(gig)


## Regroupe les evenements repetitifs (messages, charges...) pour un resume lisible
func _condense(evs: Array) -> Array:
	var out := []
	var msgs := 0
	var weeks := 0
	var charges := 0
	var streams := 0
	var invest := 0
	for e in evs:
		var t: String = e
		var num := int(t.get_slice(":", 1).replace("EUR", "").replace("+", "").replace(" ", "").strip_edges()) if ":" in t else 0
		if t.begins_with("Nouveau message de"):
			msgs += 1
		elif t.begins_with("Charges de la semaine"):
			weeks += 1
			charges += num
		elif t.begins_with("Écoutes de la semaine"):
			streams += num
		elif t.begins_with("Investissements :"):
			invest += num
		else:
			out.append(t)
	if weeks > 0:
		out.append("Charges (%d semaine%s) : %d EUR" % [weeks, "s" if weeks > 1 else "", charges])
	if streams > 0:
		out.append("Écoutes : %d" % streams)
	if invest != 0:
		out.append("Investissements : %+d EUR" % invest)
	if msgs > 0:
		out.append("%d nouveau%s message%s (onglet Messages)" % [msgs, "x" if msgs > 1 else "", "s" if msgs > 1 else ""])
	return out


func _on_finished(res: Dictionary) -> void:
	gig.queue_free()
	gig = null
	_clear()
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(c)
	var card := _card(c, res.venue.color)
	card.custom_minimum_size.x = 760
	var ctx: Dictionary = res.ctx
	var where: String = res.venue.name + ((" - " + ctx.city.name) if not ctx.is_empty() else "")
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 26)
	card.add_child(top)
	var grade := "S" if res.avg >= 85 else ("A" if res.avg >= 70 else ("B" if res.avg >= 55 else ("C" if res.avg >= 40 else "D")))
	var gcol: Color = {"S": UITheme.GOLD, "A": Color(0.3, 1, 0.55), "B": Color(0.3, 0.8, 1), "C": Color(1, 0.6, 0.2), "D": UITheme.LIVE}[grade]
	var gl := _title(grade, 120, top, gcol)
	gl.custom_minimum_size.x = 110
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.pivot_offset = Vector2(55, 70)
	gl.scale = Vector2(2.2, 2.2)
	gl.modulate.a = 0.0
	var gtw := gl.create_tween().set_parallel()
	gtw.tween_property(gl, "scale", Vector2.ONE, 0.45).set_delay(0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	gtw.tween_property(gl, "modulate:a", 1.0, 0.25).set_delay(0.5)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 2)
	top.add_child(info)
	var cap := _label(("FIN DU TUTORIEL" if res.mode == "tutorial" else "FIN DU SET"), info, 15)
	cap.theme_type_variation = "Caption"
	_title(where, 30, info, Color.WHITE)
	var big := _title("0 %", 40, info, res.venue.color)
	var stat := big.create_tween()
	stat.tween_method(func(v: float): big.text = "%.0f %%  ÉNERGIE MOYENNE" % v, 0.0, float(res.avg), 1.0).set_delay(0.15)
	_label("Pic %.0f %%   ·   Transitions propres %d   ·   Drops %d   ·   Trainwreck %.0f s" % [res.peak, res.transitions, res.drops, res.wreck], card)
	# le detail defile : le bouton de retour reste toujours visible
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size.y = 430
	card.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 4)
	sc.add_child(body)
	var main_card := card
	card = body
	if not ctx.is_empty() and not ctx.battle.is_empty():
		_label("Énergie moyenne de %s : %.0f %%" % [ctx.battle.name, res.rival_avg], card, 18)
	if res.mode == "career" and not ctx.is_empty():
		_label("Réputation : %+d" % res.rep, card, 18)
		var lines := Career.complete_gig(res, ctx)
		for l in lines:
			_label(l, card, 16)
		var evs := _condense(pending_events)
		if evs.size() > 0:
			var hd := _label("PENDANT CE TEMPS", card, 13)
			hd.theme_type_variation = "Caption"
		for e in evs:
			var el := _label(e, card, 13)
			el.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
			el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pending_events = []
		if ctx.booking.has("party") and res.avg >= 50.0:
			Game.unlock("party")
		Game.save_game()
		var ap := Career.afterparty()
		var apc := _card(card, Color(1, 0.85, 0.2))
		_title("AFTERPARTY : " + ap.t, 17, apc, Color(1, 0.85, 0.2))
		var res_lbl := _label("", apc, 14)
		var btns := HBoxContainer.new()
		apc.add_child(btns)
		for ch in ap.c:
			_btn(ch[0], func():
				res_lbl.text = Career.apply_after(ch[1]) + "  (choix : %s)" % ch[0]
				for b in btns.get_children():
					b.disabled = true
				Game.save_game(), btns)
	elif res.mode != "career":
		_label("Pas de cachet dans ce mode", card)
	if res.rank >= 0:
		_label("Classement de la salle : %de place !" % (res.rank + 1), card, 16).add_theme_color_override("font_color", Color(1, 0.85, 0.2))
	for a in res.achievements:
		_label("SUCCÈS : " + a, card).add_theme_color_override("font_color", Color(0.3, 1, 0.4))
	for l in body.get_children():
		if l is Label:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card = main_card
	_btn("Retour au menu", _show_menu, card)
	_wire(screen)
	sfx("whoosh")


func _exit_tree() -> void:
	if thread and thread.is_started():
		thread.wait_to_finish()
