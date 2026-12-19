class_name UITheme
extends RefCounted
## Theme "Broadcast festival premium" : graphite, angles nets, typo condensee (Barlow) + Inter.

const BG := Color(0.035, 0.038, 0.048)
const PANEL := Color(0.065, 0.07, 0.085, 0.94)
const LINE := Color(1, 1, 1, 0.09)
const TEXT := Color(0.93, 0.94, 0.96)
const MUTED := Color(0.6, 0.63, 0.7)
const GOLD := Color(1.0, 0.78, 0.25)
const LIVE := Color(1.0, 0.16, 0.22)

static var _fonts := {}


static func font(kind: String) -> Font:
	if _fonts.has(kind):
		return _fonts[kind]
	var f: Font
	match kind:
		"head":
			f = load("res://assets/fonts/BarlowCondensed-ExtraBold.ttf")
		"bold":
			f = load("res://assets/fonts/BarlowCondensed-Bold.ttf")
		"semi":
			f = load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
		"cond":
			f = load("res://assets/fonts/BarlowCondensed-Medium.ttf")
		"body_bold":
			var v := FontVariation.new()
			v.base_font = load("res://assets/fonts/Inter.ttf")
			v.variation_opentype = {"wght": 650}
			f = v
		_:
			var v2 := FontVariation.new()
			v2.base_font = load("res://assets/fonts/Inter.ttf")
			v2.variation_opentype = {"wght": 430}
			f = v2
	_fonts[kind] = f
	return f


static func sb(bg: Color, border := Color(0, 0, 0, 0), bw := 0, radius := 3, glow := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.anti_aliasing = true
	if glow > 0:
		s.shadow_color = Color(border, 0.35)
		s.shadow_size = glow
	return s


## Style de bouton avec un liseré d'accent en bas (look regie TV)
static func _btn(bg: Color, accent: Color, under := 2) -> StyleBoxFlat:
	var s := sb(bg, LINE, 1, 3)
	s.border_color = accent
	s.border_width_left = 0
	s.border_width_right = 0
	s.border_width_top = 0
	s.border_width_bottom = under
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s


static func make(accent: Color, font_size := 14) -> Theme:
	var t := Theme.new()
	t.default_font = font("body")
	t.default_font_size = font_size
	# Boutons : condense, liseré d'accent
	t.set_font("font", "Button", font("semi"))
	t.set_font_size("font_size", "Button", font_size + 3)
	t.set_stylebox("normal", "Button", _btn(Color(0.1, 0.105, 0.125), Color(accent, 0.45)))
	t.set_stylebox("hover", "Button", _btn(Color(0.15, 0.155, 0.18), accent, 3))
	t.set_stylebox("pressed", "Button", _btn(Color(accent, 0.55), accent, 3))
	t.set_stylebox("hover_pressed", "Button", _btn(Color(accent, 0.65), accent, 3))
	t.set_stylebox("disabled", "Button", _btn(Color(0.07, 0.07, 0.08), Color(1, 1, 1, 0.05)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_hover_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.38, 0.4, 0.45))
	t.set_color("icon_normal_color", "Button", Color(0.85, 0.87, 0.92))
	t.set_constant("h_separation", "Button", 8)
	# Variation "NavButton" : barre laterale
	t.set_type_variation("NavButton", "Button")
	var nav_n := sb(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2)
	nav_n.content_margin_left = 16
	nav_n.content_margin_top = 6
	nav_n.content_margin_bottom = 6
	var nav_h := nav_n.duplicate() as StyleBoxFlat
	nav_h.bg_color = Color(1, 1, 1, 0.05)
	var nav_p := nav_n.duplicate() as StyleBoxFlat
	nav_p.bg_color = Color(accent, 0.16)
	nav_p.border_color = accent
	nav_p.border_width_left = 4
	nav_p.content_margin_left = 12
	t.set_stylebox("normal", "NavButton", nav_n)
	t.set_stylebox("hover", "NavButton", nav_h)
	t.set_stylebox("pressed", "NavButton", nav_p)
	t.set_stylebox("hover_pressed", "NavButton", nav_p)
	t.set_font_size("font_size", "NavButton", font_size + 2)
	t.set_color("font_color", "NavButton", MUTED)
	t.set_color("icon_normal_color", "NavButton", MUTED)
	t.set_color("icon_pressed_color", "NavButton", accent)
	t.set_color("icon_hover_color", "NavButton", Color.WHITE)
	t.set_color("icon_hover_pressed_color", "NavButton", accent)
	# OptionButton / menus
	for st in ["normal", "hover", "pressed", "disabled"]:
		t.set_stylebox(st, "OptionButton", t.get_stylebox(st, "Button"))
	t.set_stylebox("focus", "OptionButton", StyleBoxEmpty.new())
	t.set_font("font", "OptionButton", font("body"))
	t.set_font_size("font_size", "OptionButton", font_size)
	t.set_stylebox("panel", "PopupMenu", sb(Color(0.07, 0.075, 0.09, 0.98), LINE, 1, 3))
	t.set_stylebox("hover", "PopupMenu", sb(Color(accent, 0.35)))
	# Panneaux
	var pan := sb(PANEL, LINE, 1, 4)
	pan.shadow_color = Color(0, 0, 0, 0.45)
	pan.shadow_size = 12
	pan.content_margin_left = 16
	pan.content_margin_right = 16
	pan.content_margin_top = 12
	pan.content_margin_bottom = 12
	t.set_stylebox("panel", "PanelContainer", pan)
	t.set_stylebox("panel", "TabContainer", sb(Color(0.04, 0.042, 0.05, 0.9), LINE, 1, 3))
	var tsel := _btn(Color(accent, 0.22), accent, 3)
	var tun := _btn(Color(0.07, 0.072, 0.085), Color(0, 0, 0, 0), 0)
	t.set_stylebox("tab_selected", "TabContainer", tsel)
	t.set_stylebox("tab_unselected", "TabContainer", tun)
	t.set_stylebox("tab_hovered", "TabContainer", _btn(Color(0.12, 0.12, 0.14), Color(accent, 0.5)))
	t.set_font("font", "TabContainer", font("semi"))
	t.set_font_size("font_size", "TabContainer", font_size + 2)
	# Fenetres / dialogues
	var win := sb(Color(0.07, 0.074, 0.09, 0.98), accent, 0, 4)
	win.border_width_top = 3
	win.expand_margin_top = 30
	t.set_stylebox("embedded_border", "Window", win)
	t.set_stylebox("embedded_unfocused_border", "Window", win)
	t.set_font("title_font", "Window", font("bold"))
	t.set_font_size("title_font_size", "Window", 20)
	t.set_color("title_color", "Window", TEXT)
	t.set_stylebox("panel", "AcceptDialog", sb(Color(0.07, 0.074, 0.09, 0.98)))
	# Champs
	t.set_stylebox("normal", "LineEdit", _btn(Color(0.05, 0.052, 0.062), Color(1, 1, 1, 0.12), 1))
	t.set_stylebox("focus", "LineEdit", _btn(Color(0.05, 0.052, 0.062), accent, 2))
	# Curseurs
	var track := sb(Color(0.02, 0.02, 0.025), LINE, 1, 2)
	track.set_content_margin_all(3)
	var area := sb(Color(accent, 0.65), Color(0, 0, 0, 0), 0, 2)
	for sl in ["HSlider", "VSlider"]:
		t.set_stylebox("slider", sl, track)
		t.set_stylebox("grabber_area", sl, area)
		t.set_stylebox("grabber_area_highlight", sl, area)
	var gtex := _grabber(Vector2i(26, 14), accent, true)
	t.set_icon("grabber", "VSlider", gtex)
	t.set_icon("grabber_highlight", "VSlider", gtex)
	var htex := _grabber(Vector2i(14, 26), accent, false)
	t.set_icon("grabber", "HSlider", htex)
	t.set_icon("grabber_highlight", "HSlider", htex)
	# Barres de progression
	var pbg := sb(Color(0.02, 0.02, 0.025, 0.9), LINE, 1, 2)
	pbg.set_content_margin_all(0)
	t.set_stylebox("background", "ProgressBar", pbg)
	var pf := sb(accent, Color(0, 0, 0, 0), 0, 2)
	pf.set_content_margin_all(0)
	t.set_stylebox("fill", "ProgressBar", pf)
	t.set_font("font", "ProgressBar", font("semi"))
	# Barres de defilement fines
	for sc in ["VScrollBar", "HScrollBar"]:
		var g := sb(Color(1, 1, 1, 0.18), Color(0, 0, 0, 0), 0, 3)
		g.set_content_margin_all(3)
		t.set_stylebox("grabber", sc, g)
		var gh := sb(Color(accent, 0.8), Color(0, 0, 0, 0), 0, 3)
		gh.set_content_margin_all(3)
		t.set_stylebox("grabber_highlight", sc, gh)
		t.set_stylebox("grabber_pressed", sc, gh)
		var sc_bg := sb(Color(0, 0, 0, 0.2), Color(0, 0, 0, 0), 0, 3)
		sc_bg.set_content_margin_all(3)
		t.set_stylebox("scroll", sc, sc_bg)
	# Texte
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.75))
	t.set_constant("outline_size", "Label", 0)
	t.set_constant("line_spacing", "Label", 2)
	# Variations de titres
	for v in [["H1", "head", 46], ["H2", "bold", 28], ["H3", "semi", 21], ["Caption", "cond", 14]]:
		t.set_type_variation(v[0], "Label")
		t.set_font("font", v[0], font(v[1]))
		t.set_font_size("font_size", v[0], v[2])
	t.set_color("font_color", "Caption", MUTED)
	# Infobulles
	var tp := sb(Color(0.05, 0.055, 0.07, 0.97), accent, 1, 3)
	tp.border_width_left = 3
	tp.content_margin_left = 12
	tp.content_margin_right = 12
	tp.content_margin_top = 8
	tp.content_margin_bottom = 8
	t.set_stylebox("panel", "TooltipPanel", tp)
	t.set_font("font", "TooltipLabel", font("body"))
	t.set_font_size("font_size", "TooltipLabel", 14)
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font("font", "CheckBox", font("body"))
	t.set_font("font", "CheckButton", font("body"))
	return t


static func _grabber(sz: Vector2i, accent: Color, horiz_line: bool) -> ImageTexture:
	var img := Image.create(sz.x, sz.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in sz.x:
		for y in sz.y:
			var edge := x == 0 or y == 0 or x == sz.x - 1 or y == sz.y - 1
			img.set_pixel(x, y, Color(0.35, 0.36, 0.4) if edge else Color(0.9, 0.91, 0.94).lerp(Color(0.62, 0.63, 0.67), float(y) / sz.y))
	if horiz_line:
		for x in range(2, sz.x - 2):
			img.set_pixel(x, sz.y / 2, accent)
			img.set_pixel(x, sz.y / 2 - 1, accent)
	else:
		for y in range(2, sz.y - 2):
			img.set_pixel(sz.x / 2, y, accent)
			img.set_pixel(sz.x / 2 - 1, y, accent)
	return ImageTexture.create_from_image(img)


## Pastille "LIVE" de retransmission
static func live_badge(text := "LIVE") -> PanelContainer:
	var p := PanelContainer.new()
	var s := sb(LIVE, Color(0, 0, 0, 0), 0, 2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", s)
	var l := Label.new()
	l.text = "●  " + text
	l.add_theme_font_override("font", font("bold"))
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color.WHITE)
	p.add_child(l)
	return p


## Puce de statistique : icone + valeur + legende
static func stat_chip(icon: String, value: String, caption: String, col := TEXT) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	var ic := TextureRect.new()
	ic.texture = Icons.tex(icon, 22)
	ic.modulate = Color(col, 0.85)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	ic.custom_minimum_size = Vector2(22, 22)
	hb.add_child(ic)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", -4)
	hb.add_child(vb)
	var v := Label.new()
	v.text = value
	v.add_theme_font_override("font", font("bold"))
	v.add_theme_font_size_override("font_size", 22)
	v.add_theme_color_override("font_color", col)
	vb.add_child(v)
	hb.mouse_filter = Control.MOUSE_FILTER_STOP
	hb.tooltip_text = tip(caption)
	var c := Label.new()
	c.text = caption.to_upper()
	c.add_theme_font_override("font", font("cond"))
	c.add_theme_font_size_override("font_size", 12)
	c.add_theme_color_override("font_color", MUTED)
	vb.add_child(c)
	return hb


## Textes d'aide des infobulles (cle = texte du bouton ou de la stat, en majuscules ou debut de texte)
const TIPS := {
	"ARGENT": "Ton argent. Sert à acheter du matériel, des véhicules, une maison, à payer ton équipe et tes voyages.",
	"TOP MONDIAL": "Ton classement parmi les 100 meilleurs DJ du monde. Il dépend de ta réputation comparée à celle des autres DJ.",
	"RÉPUTATION": "Ta notoriété dans le milieu. Elle monte avec les bons sets, les festivals, les médias. Elle débloque les grandes salles et les meilleurs managers.",
	"FANS": "Les gens qui te suivent. Ils font monter tes streams, tes ventes de merch et le monde à tes soirées.",
	"FATIGUE": "Ta fatigue. Au-delà de 70 %, tu joues moins bien ; à 100 %, c'est le burn-out (plusieurs jours sans jouer). Repose-toi, voyage confortablement, prends soin de ta santé.",
	"SAISON": "La saison change les cachets et les prix : Ibiza paie très cher l'été, les clubs paient plus en hiver.",
	"ABONNÉS": "Tes abonnés sur les réseaux. Plus il y en a, plus tes posts sont vus.",
	"ÉNERGIE": "L'énergie de la foule. Elle monte avec des transitions propres, des drops bien préparés et un son qui ne s'arrête jamais. Elle baisse si ton calage déraille ou s'il y a un blanc.",
	"HI": "Égaliseur aigus de la platine.",
	"MID": "Égaliseur médiums de la platine.",
	"LOW": "Égaliseur basses. Astuce : coupe les basses du morceau qui arrive, puis échange-les au moment du drop.",
	"FILT": "Filtre : vers le bas, passe-bas (son étouffé) ; vers le haut, passe-haut (son aigu). Parfait pour les montées.",
	"VOL A": "Volume de la platine A.",
	"VOL B": "Volume de la platine B.",
	"PARTIR ET JOUER": "Voyage jusqu'à la ville (ça peut prendre des jours et de la fatigue), puis lance le set.",
	"ACCEPTER": "Ajoute cette date à ton agenda.",
	"SE REPOSER 1 JOUR": "Passe une journée sans jouer : la fatigue baisse et ton sommeil s'améliore.",
	"SE REPOSER 3 JOURS": "Trois jours de repos : grosse récupération.",
	"AFFICHE": "Voir l'affiche du festival. Ton nom grossit avec ton classement.",
	"VOIR L'AFFICHE": "Voir l'affiche du festival. Ton nom grossit avec ton classement.",
	"MESSAGE": "Écrire à ce DJ (gratuit, une fois par jour) : la relation peut monter un peu.",
	"DÎNER": "Inviter ce DJ à dîner : la relation monte beaucoup plus.",
	"ÉCOUTER": "Calcule et écoute ton morceau avant de l'enregistrer.",
	"ENREGISTRER LE MORCEAU": "Enregistre le morceau dans ton dossier musique : tu pourras le jouer en set et le sortir.",
	"DORMIR": "Une grosse nuit : sommeil +30, fatigue -10, un jour passe.",
	"SÉANCE DE SPORT": "Forme +4 mais fatigue +4. Une bonne forme ralentit la fatigue des sets marathon.",
	"POSTER LE CLIP": "Publie le clip de ce set. Plus le set était bon et plein de drops, plus il a de chances de devenir viral.",
	"TUTORIEL": "Apprends les bases du mix pas à pas.",
	"NOUVELLE CARRIÈRE": "Efface ta carrière et recommence à zéro.",
	"QUITTER": "Fermer le jeu (la partie est sauvegardée).",
	"AGENDA": "Tes dates à venir, les offres de ton manager et ton journal.",
	"CARTE DU MONDE": "Les villes et les salles du jeu. Certaines se débloquent avec ta réputation.",
	"ÉQUIPE ET VIE": "Manager, équipe, véhicules, logement et santé.",
	"STUDIO": "Produis tes propres morceaux, sors des EP et des albums, réponds aux demandes de remix.",
	"CÉLÉBRITÉ": "Presse, rivaux, médias, fan-clubs et palmarès du Top 100.",
	"RÉSEAUX": "Poste les clips de tes sets et fais grandir tes abonnés.",
	"MESSAGES": "Les messages des autres DJ et de tes fans.",
	"DJ ET COLLABS": "Tes relations avec les autres DJ : collabs, b2b, amitiés.",
	"BUSINESS": "Sponsors, merch, label et soirées que tu organises.",
	"INVESTISSEMENTS": "Bar, club, immobilier, bourse : des revenus chaque semaine.",
	"MATÉRIEL": "Achète des effets de scène : lasers, pyro, CO2, drones... Ils augmentent l'énergie.",
	"STYLE": "Ton avatar, ton masque, ta tenue et ton booth.",
	"COMPÉTENCES": "Dépense tes points de compétence pour améliorer ton jeu.",
	"SUCCÈS": "Les trophées débloqués.",
	"MODE LIBRE": "Joue dans n'importe quelle salle débloquée, sans conséquence sur ta carrière.",
	"MUSIQUE": "Ta bibliothèque de morceaux et le dossier où mettre tes MP3.",
	"OPTIONS": "Nom de DJ, plein écran, qualité graphique, volume.",
}


static func tip(text: String) -> String:
	var k := text.strip_edges().to_upper()
	if TIPS.has(k):
		return TIPS[k]
	var best := ""
	for key in TIPS:
		if k.begins_with(key) and key.length() > best.length():
			best = key
	return TIPS[best] if best != "" else ""
