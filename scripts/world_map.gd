class_name WorldMap
extends Control
## Carte du monde : villes (debloquees / verrouillees), ville actuelle, trajets vers tes dates.

const LANDS := [
	[Vector2(0.05, 0.15), Vector2(0.3, 0.1), Vector2(0.35, 0.2), Vector2(0.28, 0.35), Vector2(0.2, 0.45), Vector2(0.15, 0.38), Vector2(0.08, 0.3)],
	[Vector2(0.27, 0.48), Vector2(0.37, 0.52), Vector2(0.36, 0.68), Vector2(0.3, 0.85), Vector2(0.28, 0.7)],
	[Vector2(0.44, 0.18), Vector2(0.56, 0.15), Vector2(0.58, 0.3), Vector2(0.5, 0.37), Vector2(0.44, 0.36), Vector2(0.45, 0.28)],
	[Vector2(0.44, 0.39), Vector2(0.58, 0.38), Vector2(0.62, 0.5), Vector2(0.56, 0.72), Vector2(0.5, 0.68), Vector2(0.45, 0.5)],
	[Vector2(0.58, 0.12), Vector2(0.9, 0.12), Vector2(0.92, 0.3), Vector2(0.85, 0.45), Vector2(0.72, 0.5), Vector2(0.62, 0.38), Vector2(0.58, 0.3)],
	[Vector2(0.8, 0.62), Vector2(0.92, 0.62), Vector2(0.93, 0.75), Vector2(0.82, 0.76)],
]

var hover := ""
var t := 0.0

const EU_MIN := Vector2(0.44, 0.24)
const EU_MAX := Vector2(0.55, 0.37)
const INSET := Rect2(0.015, 0.47, 0.25, 0.44)


## Position a l'ecran d'une ville (dans l'encart zoome pour l'Europe)
func city_pos(c: Dictionary) -> Vector2:
	if c.region == "eu":
		var r := Rect2(INSET.position * size, INSET.size * size).grow(-30)
		var u: Vector2 = (c.pos - EU_MIN) / (EU_MAX - EU_MIN)
		return r.position + u * r.size
	return c.pos * size


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(800, 450)


func _process(d: float) -> void:
	t += d
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		hover = ""
		for c in Career.CITIES:
			if city_pos(c).distance_to(ev.position) < 14:
				hover = c.id


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.07, 0.9))
	for x in range(0, int(size.x), 40):
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.1, 0.15, 0.25, 0.3))
	for y in range(0, int(size.y), 40):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.1, 0.15, 0.25, 0.3))
	for land in LANDS:
		var pts := PackedVector2Array()
		for p in land:
			pts.append(p * size)
		draw_colored_polygon(pts, Color(0.1, 0.13, 0.2))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.2, 0.5, 0.9, 0.6), 2.0)
	var cr := Game.cr
	var cur := Career.city(cr.city)
	var font := get_theme_default_font()
	# Cadre Europe + encart zoome
	var eu := Rect2(EU_MIN * size, (EU_MAX - EU_MIN) * size)
	var ins := Rect2(INSET.position * size, INSET.size * size)
	draw_rect(ins, Color(0.03, 0.05, 0.1, 0.95))
	draw_rect(eu, Color(1, 0.2, 0.35, 0.8), false, 1.5)
	draw_rect(ins, Color(1, 0.2, 0.35, 0.8), false, 1.5)
	draw_line(eu.position + Vector2(0, eu.size.y), ins.position + Vector2(ins.size.x, 0), Color(1, 0.2, 0.35, 0.4), 1.0)
	draw_string(font, ins.position + Vector2(10, 20), "EUROPE (zoom)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.4, 0.5))
	for c in Career.CITIES:
		if c.region == "eu":
			draw_circle(c.pos * size, 3.0, Color(1, 0.2, 0.35, 0.8))
	# Trajets vers les dates
	for b in cr.bookings:
		var to := Career.city(b.city)
		var a: Vector2 = city_pos(cur)
		var z: Vector2 = city_pos(to)
		var mid := (a + z) * 0.5 - Vector2(0, a.distance_to(z) * 0.25)
		var pts := PackedVector2Array()
		for k in 21:
			var u := k / 20.0
			pts.append(a.lerp(mid, u).lerp(mid.lerp(z, u), u))
		draw_polyline(pts, Color(1, 0.85, 0.2, 0.8), 2.0)
	for c in Career.CITIES:
		var p: Vector2 = city_pos(c)
		var ok := Career.city_unlocked(c)
		var booked: bool = cr.bookings.any(func(b): return b.city == c.id)
		var col := Color(1, 0.2, 0.35) if ok else Color(0.35, 0.35, 0.4)
		if booked:
			col = Color(1, 0.85, 0.2)
		draw_circle(p, 7.0 + (2.0 * sin(t * 4.0) if booked else 0.0), col)
		if c.id == cr.city:
			draw_arc(p, 13.0, 0, TAU, 32, Color.WHITE, 2.0)
		var off := Vector2(10, -8)
		var tw := font.get_string_size(c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var lead := false
		match c.id:
			"paris", "barcelona", "fraga", "london":
				off = Vector2(-10 - tw, -6)
			"ibiza", "prague", "dour", "lyon":
				off = Vector2(10, 18)
			"hilvarenbeek":
				off = Vector2(12, 52)
				lead = true
			"brussels":
				off = Vector2(-55 - tw, 16)
				lead = true
			"arnhem":
				off = Vector2(10, -4)
			"berlin":
				off = Vector2(12, 16)
		if lead:
			var anchor := p + off + (Vector2(-3, -5) if off.x > 0 else Vector2(tw + 3, -5))
			draw_line(p, anchor, Color(col, 0.6), 1.0)
		draw_string(font, p + off, c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col.lightened(0.3))
	if hover != "":
		var c := Career.city(hover)
		var plan := Career.travel_plan(cr.city, hover)
		var lines := [
			"%s (%s)" % [c.name, c.country],
			"Goût du public : %s" % Career.TASTE_NAMES[c.taste],
			"Cachets x%.2f" % c.mult,
			("Débloquée" if Career.city_unlocked(c) else "Réputation %d requise" % c.fame),
			"Voyage : %s, %d km, +%d fatigue, %d EUR" % [plan.how, int(plan.km), int(plan.fatigue), plan.cost],
		]
		var p: Vector2 = city_pos(c) + Vector2(16, 10)
		p.x = minf(p.x, size.x - 330)
		p.y = minf(p.y, size.y - 22 * lines.size() - 14)
		draw_rect(Rect2(p, Vector2(320, 22 * lines.size() + 10)), Color(0, 0, 0, 0.85))
		draw_rect(Rect2(p, Vector2(320, 22 * lines.size() + 10)), Color(1, 0.2, 0.35), false, 1.0)
		for k in lines.size():
			draw_string(font, p + Vector2(10, 22 + k * 22), lines[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	draw_string(font, Vector2(14, size.y - 14), "Survole une ville pour voir ses infos.  Cercle blanc = ta position.  Jaune = tes dates.", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.7, 0.7, 0.8))
