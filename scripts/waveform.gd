class_name Waveform
extends Control
## Forme d'onde defilante (zoom) + vue d'ensemble, grille des temps, hot cues, boucle.

const WINDOW := 6.0  # secondes visibles
const HOP := 0.01

var deck: Deck
var color := Color(1, 0.3, 0.2)
var overview_h := 12.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size.y = 52


func _process(_d: float) -> void:
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	# clic sur la vue d'ensemble = deplacement dans le morceau
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and deck and deck.has_track():
		if ev.position.y > size.y - overview_h - 2:
			deck.seek(ev.position.x / size.x * deck.length())


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.03))
	if deck == null or not deck.has_track():
		return
	var wave: Dictionary = deck.track.get("wave", {})
	var bass: PackedFloat32Array = wave.get("bass", PackedFloat32Array())
	var full: PackedFloat32Array = wave.get("full", PackedFloat32Array())
	var n := bass.size()
	var hop: float = wave.get("hop", HOP)
	var h := size.y - overview_h - 4
	var mid := h * 0.5
	var w := size.x
	var pos := deck.position()
	var t0 := pos - WINDOW * 0.5
	var px_s := w / WINDOW

	# Boucle
	if deck.loop_on:
		var x0 := (deck.loop_a - t0) * px_s
		var x1 := (deck.loop_b - t0) * px_s
		draw_rect(Rect2(x0, 0, x1 - x0, h), Color(0.2, 1, 0.3, 0.18))

	# Onde
	if n > 0:
		var lines_f := PackedVector2Array()
		var lines_b := PackedVector2Array()
		var step := 2
		var loops: bool = deck.track.get("gen", false)
		for x in range(0, int(w), step):
			var t := t0 + x / px_s
			var i := int(t / hop)
			if loops:
				i = posmod(i, n)
			elif i < 0 or i >= n:
				continue
			var f := full[i] * mid * 0.95
			var b := bass[i] * mid * 0.95
			lines_f.append(Vector2(x, mid - f))
			lines_f.append(Vector2(x, mid + f))
			lines_b.append(Vector2(x, mid - b))
			lines_b.append(Vector2(x, mid + b))
		if lines_f.size() > 1:
			draw_multiline(lines_f, Color(0.35, 0.75, 1.0, 0.8), step)
		if lines_b.size() > 1:
			draw_multiline(lines_b, color, step)

	# Grille des temps
	var spb := deck.spb()
	var first := ceilf((t0 - deck.offset()) / spb)
	var bt := deck.offset() + first * spb
	var k := int(first)
	while bt < t0 + WINDOW:
		var x := (bt - t0) * px_s
		var bar := posmod(k, 4) == 0
		draw_line(Vector2(x, 0), Vector2(x, h * (1.0 if bar else 0.15)), Color(1, 1, 1, 0.5 if bar else 0.3), 1.0)
		bt += spb
		k += 1

	# Hot cues
	for c in 4:
		var hc: float = deck.hot_cues[c]
		if hc >= 0.0:
			var x := (hc - t0) * px_s
			draw_line(Vector2(x, 0), Vector2(x, h), Color(1, 0.8, 0.1), 2.0)
			draw_string(get_theme_default_font(), Vector2(x + 2, 12), str(c + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 0.8, 0.1))

	# Tete de lecture
	draw_line(Vector2(w * 0.5, 0), Vector2(w * 0.5, h), Color.WHITE, 2.0)

	# Vue d'ensemble
	var oy := size.y - overview_h
	draw_rect(Rect2(0, oy, w, overview_h), Color(0.08, 0.08, 0.1))
	if n > 0:
		var ov := PackedVector2Array()
		for x in range(0, int(w), 2):
			var i := int(x / w * n)
			var a := full[i] * overview_h * 0.5
			ov.append(Vector2(x, oy + overview_h * 0.5 - a))
			ov.append(Vector2(x, oy + overview_h * 0.5 + a))
		draw_multiline(ov, Color(0.5, 0.5, 0.6), 2)
	var px := pos / deck.length() * w
	draw_rect(Rect2(0, oy, px, overview_h), Color(1, 1, 1, 0.12))
	draw_line(Vector2(px, oy), Vector2(px, oy + overview_h), color, 2.0)
