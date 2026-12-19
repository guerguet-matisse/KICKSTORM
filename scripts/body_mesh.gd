class_name BodyMesh
extends RefCounted
## Maillages de personnages generes : membres effiles, torse sculpte, tete avec visage.

static var _cache := {}


## Membre effile le long de Y, centre a l'origine (comme une CapsuleMesh).
static func limb(r_top: float, r_bot: float, length: float, seg := 8) -> ArrayMesh:
	var key := "limb_%.3f_%.3f_%.3f" % [r_top, r_bot, length]
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	var h := length * 0.5
	# calotte basse, corps, calotte haute
	var prof := []
	for k in 4:
		var a := PI * 0.5 * (1.0 - k / 4.0)
		prof.append(Vector2(r_bot * cos(a), -h - r_bot * sin(a) * 0.6))
	for k in 5:
		var u := k / 4.0
		prof.append(Vector2(lerpf(r_bot, r_top, u), lerpf(-h, h, u)))
	for k in range(1, 5):
		var a := PI * 0.5 * k / 4.0
		prof.append(Vector2(r_top * cos(a), h + r_top * sin(a) * 0.6))
	for p in prof:
		var ring := []
		for s in seg:
			var a := TAU * s / seg
			ring.append(Vector3(cos(a) * p.x, p.y, sin(a) * p.x))
		rings.append(ring)
	for r in rings.size() - 1:
		for s in seg:
			var a: Vector3 = rings[r][s]
			var b: Vector3 = rings[r][(s + 1) % seg]
			var c: Vector3 = rings[r + 1][s]
			var d: Vector3 = rings[r + 1][(s + 1) % seg]
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(b)
			st.add_vertex(b)
			st.add_vertex(c)
			st.add_vertex(d)
	st.generate_normals()
	var m := st.commit()
	_cache[key] = m
	return m


## Torse : section elliptique (largeur, profondeur) le long de Y, hauteur ~0.62.
static func torso(scale := 1.0) -> ArrayMesh:
	var key := "torso_%.2f" % scale
	if _cache.has(key):
		return _cache[key]
	var prof := [
		[-0.33, 0.10, 0.08], [-0.31, 0.165, 0.11], [-0.2, 0.16, 0.105], [-0.1, 0.145, 0.1], [0.02, 0.16, 0.11],
		[0.14, 0.195, 0.125], [0.22, 0.215, 0.12], [0.27, 0.2, 0.105], [0.3, 0.12, 0.08], [0.33, 0.06, 0.055],
	]
	var seg := 12
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	for p in prof:
		var ring := []
		for s in seg:
			var a := TAU * s / seg
			ring.append(Vector3(cos(a) * p[1], p[0], sin(a) * p[2]) * scale)
		rings.append(ring)
	for r in rings.size() - 1:
		for s in seg:
			var a: Vector3 = rings[r][s]
			var b: Vector3 = rings[r][(s + 1) % seg]
			var c: Vector3 = rings[r + 1][s]
			var d: Vector3 = rings[r + 1][(s + 1) % seg]
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(b)
			st.add_vertex(b)
			st.add_vertex(c)
			st.add_vertex(d)
	# fonds
	var bot := Vector3(0, prof[0][0], 0) * scale
	var top := Vector3(0, prof[-1][0], 0) * scale
	for s in seg:
		st.add_vertex(bot)
		st.add_vertex(rings[0][s])
		st.add_vertex(rings[0][(s + 1) % seg])
		st.add_vertex(top)
		st.add_vertex(rings[-1][(s + 1) % seg])
		st.add_vertex(rings[-1][s])
	st.generate_normals()
	var m := st.commit()
	_cache[key] = m
	return m


## Tete ovale avec UV pour la texture de visage (visage cote -Z).
static func head() -> ArrayMesh:
	if _cache.has("head"):
		return _cache["head"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rx := 0.105
	var ry := 0.13
	var rz := 0.115
	var nu := 16
	var nv := 10
	var verts := []
	for j in nv + 1:
		var v := float(j) / nv
		var th := v * PI
		var row := []
		for i in nu + 1:
			var u := float(i) / nu
			var ph := (u - 0.5) * TAU
			var x := sin(th) * sin(ph)
			var y := cos(th)
			var z := -sin(th) * cos(ph)
			# machoire un peu plus etroite
			var jaw := 1.0 - 0.18 * clampf(-y, 0.0, 1.0)
			row.append([Vector3(x * rx * jaw, y * ry, z * rz * (1.0 + 0.06 * clampf(-z, 0, 1))), Vector2(u, v)])
		verts.append(row)
	for j in nv:
		for i in nu:
			var a: Array = verts[j][i]
			var b: Array = verts[j][i + 1]
			var c: Array = verts[j + 1][i]
			var d: Array = verts[j + 1][i + 1]
			for t in [a, c, b, b, c, d]:
				st.set_uv(t[1])
				st.add_vertex(t[0])
	st.generate_normals()
	var m := st.commit()
	_cache["head"] = m
	return m


## Texture de visage (peau blanche, teintee par la couleur de l'instance).
static func face_texture() -> ImageTexture:
	if _cache.has("face"):
		return _cache["face"]
	var w := 256
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1))
	var dark := Color(0.12, 0.09, 0.08)
	# yeux, sourcils, nez, bouche (centres sur u = 0.5)
	for s in [-1, 1]:
		var ex := int(w * 0.5 + s * 15)
		var ey := int(h * 0.47)
		for dx in range(-5, 6):
			for dy in range(-3, 4):
				if dx * dx / 25.0 + dy * dy / 9.0 <= 1.0:
					img.set_pixel(ex + dx, ey + dy, Color(0.95, 0.95, 0.95))
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				if dx * dx + dy * dy <= 5:
					img.set_pixel(ex + dx, ey + dy, dark)
		for dx in range(-7, 8):
			img.set_pixel(ex + dx, ey - 7 - int(abs(dx) * -0.2), dark)
			img.set_pixel(ex + dx, ey - 8 - int(abs(dx) * -0.2), dark)
	for dy in range(0, 12):
		img.set_pixel(int(w * 0.5) + 2, int(h * 0.5) + dy, Color(0.75, 0.68, 0.65))
	for dx in range(-9, 10):
		var y := int(h * 0.67 + (dx * dx) * 0.02)
		img.set_pixel(int(w * 0.5) + dx, y, Color(0.45, 0.2, 0.2))
		img.set_pixel(int(w * 0.5) + dx, y + 1, Color(0.55, 0.3, 0.3))
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_cache["face"] = t
	return t


static func hand() -> ArrayMesh:
	return limb(0.045, 0.04, 0.09, 6)
