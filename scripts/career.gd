class_name Career
extends RefCounted
## Carriere internationale : villes, agenda, voyages, vehicules, fatigue, logement, equipe,
## celebrite (fans, top 100, rivaux, presse), sorties de morceaux, sponsors, merch, meteo, saisons.

const SEASONS := ["Printemps", "Été", "Automne", "Hiver"]
const DAYS_PER_SEASON := 28

const CITIES := [
	{"id": "paris", "name": "Paris", "country": "France", "pos": Vector2(0.47, 0.30), "fame": 0, "taste": "acid", "region": "eu", "mult": 1.0},
	{"id": "prague", "name": "Prague", "country": "Tchéquie", "pos": Vector2(0.53, 0.29), "fame": 10, "taste": "screech", "region": "eu", "mult": 1.05},
	{"id": "berlin", "name": "Berlin", "country": "Allemagne", "pos": Vector2(0.52, 0.27), "fame": 20, "taste": "none", "region": "eu", "mult": 1.15},
	{"id": "london", "name": "Londres", "country": "Royaume-Uni", "pos": Vector2(0.46, 0.27), "fame": 40, "taste": "acid", "region": "eu", "mult": 1.3},
	{"id": "barcelona", "name": "Barcelone", "country": "Espagne", "pos": Vector2(0.47, 0.34), "fame": 55, "taste": "hoover", "region": "eu", "mult": 1.25},
	{"id": "amsterdam", "name": "Amsterdam", "country": "Pays-Bas", "pos": Vector2(0.49, 0.26), "fame": 70, "taste": "hoover", "region": "eu", "mult": 1.3},
	{"id": "tokyo", "name": "Tokyo", "country": "Japon", "pos": Vector2(0.86, 0.34), "fame": 100, "taste": "screech", "region": "asia", "mult": 1.9},
	{"id": "ibiza", "name": "Ibiza", "country": "Espagne", "pos": Vector2(0.48, 0.355), "fame": 120, "taste": "acid", "region": "eu", "mult": 1.6},
	{"id": "dour", "name": "Dour", "country": "Belgique", "pos": Vector2(0.479, 0.284), "fame": 200, "taste": "none", "region": "eu", "mult": 1.2},
	{"id": "detroit", "name": "Detroit", "country": "États-Unis", "pos": Vector2(0.25, 0.30), "fame": 240, "taste": "none", "region": "us", "mult": 1.8},
	{"id": "hilvarenbeek", "name": "Hilvarenbeek", "country": "Pays-Bas", "pos": Vector2(0.488, 0.274), "fame": 280, "taste": "acid", "region": "eu", "mult": 1.3},
	{"id": "fraga", "name": "Fraga", "country": "Espagne", "pos": Vector2(0.462, 0.33), "fame": 330, "taste": "hoover", "region": "eu", "mult": 1.3},
	{"id": "lyon", "name": "Lyon", "country": "France", "pos": Vector2(0.479, 0.312), "fame": 30, "taste": "acid", "region": "eu", "mult": 1.05},
	{"id": "brussels", "name": "Bruxelles", "country": "Belgique", "pos": Vector2(0.484, 0.279), "fame": 50, "taste": "none", "region": "eu", "mult": 1.15},
	{"id": "mexico", "name": "Mexico", "country": "Mexique", "pos": Vector2(0.2, 0.43), "fame": 140, "taste": "screech", "region": "us", "mult": 1.3},
	{"id": "tbilisi", "name": "Tbilissi", "country": "Géorgie", "pos": Vector2(0.6, 0.31), "fame": 160, "taste": "none", "region": "asia", "mult": 1.0},
	{"id": "saopaulo", "name": "São Paulo", "country": "Brésil", "pos": Vector2(0.335, 0.66), "fame": 180, "taste": "hoover", "region": "sa", "mult": 1.4},
	{"id": "arnhem", "name": "Arnhem", "country": "Pays-Bas", "pos": Vector2(0.499, 0.266), "fame": 400, "taste": "screech", "region": "eu", "mult": 1.4},
]
const WORLD_KM := 20000.0

const TASTE_NAMES := {"acid": "acid", "none": "industriel", "hoover": "hoover", "screech": "screech"}

const VEHICLES := [
	{"id": "car", "name": "Voiture d'occasion", "price": 3000, "fatigue": 0.8, "cost_km": 0.08, "land": true, "speed": 900},
	{"id": "van", "name": "Van aménagé", "price": 9000, "fatigue": 0.55, "cost_km": 0.1, "land": true, "speed": 800},
	{"id": "bus", "name": "Tour bus", "price": 30000, "fatigue": 0.3, "cost_km": 0.25, "land": true, "speed": 800},
	{"id": "jet", "name": "Jet privé", "price": 150000, "fatigue": 0.15, "cost_km": 1.2, "land": false, "speed": 9000},
	{"id": "moto", "name": "Moto", "price": 2500, "fatigue": 0.9, "cost_km": 0.05, "land": true, "speed": 1000},
	{"id": "sprinter", "name": "Sprinter de tournée", "price": 18000, "fatigue": 0.45, "cost_km": 0.14, "land": true, "speed": 850},
	{"id": "sport", "name": "Voiture de sport", "price": 60000, "fatigue": 0.6, "cost_km": 0.3, "land": true, "speed": 1200},
	{"id": "heli", "name": "Hélicoptère", "price": 400000, "fatigue": 0.12, "cost_km": 3.0, "land": true, "speed": 2500},
	{"id": "yacht", "name": "Yacht", "price": 900000, "fatigue": 0.08, "cost_km": 2.0, "land": true, "speed": 600},
]

const RENT_DAYS := 7


static func rent_price(v: Dictionary) -> int:
	return maxi(80, int(v.price * 0.004)) * RENT_DAYS

const HOUSING := [
	{"id": "parents", "name": "Chez tes parents", "rest": 15, "rent": 0, "studio": 0.0},
	{"id": "studio", "name": "Studio en ville", "rest": 22, "rent": 150, "studio": 0.0},
	{"id": "appart", "name": "Appartement", "rest": 30, "rent": 450, "studio": 0.0},
	{"id": "loft", "name": "Loft + home-studio", "rest": 40, "rent": 1200, "studio": 0.25},
	{"id": "villa", "name": "Villa à Ibiza", "rest": 60, "rent": 4000, "studio": 0.5},
	{"id": "maison_ams", "name": "Maison à Amsterdam (achat)", "rest": 45, "rent": 400, "studio": 0.3, "buy": 300000},
	{"id": "loft_tokyo", "name": "Loft à Tokyo (achat)", "rest": 50, "rent": 500, "studio": 0.35, "buy": 380000},
	{"id": "penthouse", "name": "Penthouse à Berlin (achat)", "rest": 55, "rent": 600, "studio": 0.4, "buy": 450000},
	{"id": "chateau", "name": "Château en France (achat)", "rest": 75, "rent": 1500, "studio": 0.6, "buy": 1200000},
]

const INVEST := [
	{"id": "bar", "name": "Bar techno", "price": 40000, "desc": "+450 à 900 EUR/sem., parfois une mauvaise semaine"},
	{"id": "festshare", "name": "Parts d'un festival", "price": 80000, "desc": "Gros revenus l'été (+3 500 EUR/sem.), rien le reste de l'année"},
	{"id": "immo", "name": "Appartement locatif", "price": 120000, "desc": "+700 EUR/sem. stable, se revend bien"},
	{"id": "club", "name": "Ton propre club", "price": 250000, "desc": "Très variable (-2 000 à +6 000 EUR/sem.), +fans chaque semaine"},
]

const MANAGERS := [
	{"name": "Aucun manager", "cut": 0.0, "offers": 2, "fee": 1.0, "sign": 0, "fame": 0},
	{"name": "Manager local", "cut": 0.10, "offers": 3, "fee": 1.15, "sign": 500, "fame": 15},
	{"name": "Manager pro", "cut": 0.15, "offers": 4, "fee": 1.35, "sign": 3000, "fame": 100},
	{"name": "Agence internationale", "cut": 0.20, "offers": 5, "fee": 1.6, "sign": 15000, "fame": 300},
]

const TEAM := [
	{"id": "lights", "name": "Éclairagiste", "desc": "+8 % d'énergie", "salary": 300, "fame": 30},
	{"id": "sound", "name": "Ingé son", "desc": "+8 % d'énergie", "salary": 350, "fame": 50},
	{"id": "cm", "name": "Community manager", "desc": "+40 % de fans gagnés", "salary": 250, "fame": 40},
	{"id": "tour", "name": "Tour manager", "desc": "-25 % de fatigue en voyage", "salary": 400, "fame": 120},
]

const SPONSORS := [
	{"name": "VoltRush (boisson énergisante)", "fame": 60, "pay": 150, "gigs": 5, "min": 50},
	{"name": "BassCore Audio (enceintes)", "fame": 120, "pay": 300, "gigs": 6, "min": 60},
	{"name": "NeonWear (vêtements)", "fame": 200, "pay": 500, "gigs": 6, "min": 60},
	{"name": "KickPhones (casques)", "fame": 320, "pay": 900, "gigs": 8, "min": 65},
	{"name": "RaveTicket (billetterie)", "fame": 450, "pay": 1600, "gigs": 8, "min": 70},
]

const MERCH := [
	{"id": "tshirt", "name": "T-shirts", "cost": 6, "price": 25},
	{"id": "cap", "name": "Casquettes", "cost": 5, "price": 20},
	{"id": "hoodie", "name": "Sweats", "cost": 15, "price": 45},
]

const RELEASE_TYPES := {
	"single": {"name": "Single", "tracks": 1, "cost": 200, "hype": 1.0},
	"ep": {"name": "EP", "tracks": 3, "cost": 800, "hype": 1.8},
	"album": {"name": "Album", "tracks": 6, "cost": 2500, "hype": 3.0},
}

const PRESS := [
	{"q": "« Ton avis sur la hardtechno à 170 BPM ? »", "a": [
		["« Plus c'est rapide, mieux c'est ! »", 6, 120, "Les ravers adorent."],
		["« Chaque BPM a sa place. »", 3, 40, "Réponse respectée."],
		["« C'est n'importe quoi. »", -5, -80, "Les fans de vitesse se fâchent."]]},
	{"q": "« Un rival dit que tu mixes avec SYNC... »", "a": [
		["« Venez me voir en battle. »", 8, 150, "Le public veut un clash !"],
		["« Je préfère ne pas répondre. »", 1, 10, "Classe, mais discret."],
		["« Lui il mixe avec ses pieds. »", -3, 200, "Buzz... mais réputation entachée."]]},
	{"q": "« Ton secret pour un bon drop ? »", "a": [
		["« Faire attendre la foule. »", 4, 60, "Réponse de pro."],
		["« Couper les basses, tout simplement. »", 2, 30, "Honnête."],
		["« Je ne révèle rien. »", 3, 50, "Mystérieux."]]},
	{"q": "« Tu sortirais un morceau commercial ? »", "a": [
		["« Jamais, je reste underground. »", 5, 90, "La scène underground approuve."],
		["« Pourquoi pas, avec un bon artiste. »", 2, 150, "Le grand public est curieux."],
		["« Si ça paie, oui. »", -4, 60, "Tes fans doutent de toi."]]},
	{"q": "« Que penses-tu des DJ qui jouent des sets préenregistrés ? »", "a": [
		["« Ce n'est pas du DJing. »", 5, 70, "Respect de la scène."],
		["« Chacun fait ce qu'il veut. »", 1, 20, "Diplomate."],
		["« J'en fais parfois. »", -8, -50, "Scandale !"]]},
	{"q": "« Ton meilleur souvenir de set ? »", "a": [
		["« Ma première date, devant 15 personnes. »", 3, 80, "Touchant."],
		["« Le prochain, toujours. »", 4, 60, "Ambitieux."],
		["« Je ne me souviens jamais de rien. »", -2, 100, "Rires dans la salle."]]},
]

const SYLL := ["kr", "va", "zor", "nek", "ta", "lix", "mo", "dra", "vex", "ul", "rex", "sa", "tor", "ny", "ka", "zen", "ox", "ri", "ble", "gar"]
const SUFFIX := ["", "", "", " X", " 303", " Noise", " Kult", " Core", " Rave", "", " Schranz", " DJ"]


# =====================================================================
# Initialisation
# =====================================================================

static func new_career() -> Dictionary:
	var c := {
		"day": 1, "fatigue": 0.0, "fans": 50, "city": "paris", "manager": 0, "team": {}, "vehicles": [],
		"housing": "parents", "offers": [], "bookings": [], "releases": [], "released_tracks": {},
		"sponsor_active": [], "sponsor_offers": [], "merch": {"tshirt": 0, "cap": 0, "hoodie": 0},
		"rivals": [], "press": {}, "log": [], "streams_week": 0, "burnout": 0, "next_id": 1, "weather": "",
		"rentals": {}, "owned_houses": [], "invest": [], "stocks": 0.0,
	}
	var rng := RandomNumberGenerator.new()
	rng.seed = 2027
	var names := {}
	while names.size() < 99:
		var n: String = (SYLL[rng.randi() % SYLL.size()] + SYLL[rng.randi() % SYLL.size()]).capitalize() + SUFFIX[rng.randi() % SUFFIX.size()]
		names[n.to_upper()] = true
	var i := 0
	for n in names:
		c.rivals.append({"name": n, "fame": int(20 + pow(rng.randf(), 2.5) * 2200), "growth": rng.randf_range(0.5, 3.0), "skill": rng.randf_range(45, 92)})
		i += 1
	return c


static func c() -> Dictionary:
	return Game.cr


static func city(id: String) -> Dictionary:
	for x in CITIES:
		if x.id == id:
			return x
	return CITIES[0]


static func season() -> int:
	return int((c().day - 1) / DAYS_PER_SEASON) % 4


static func season_name() -> String:
	return SEASONS[season()]


static func housing() -> Dictionary:
	for h in HOUSING:
		if h.id == c().housing:
			return h
	return HOUSING[0]


static func has_team(id: String) -> bool:
	return c().team.get(id, false)


static func fame() -> int:
	return Game.reputation


static func world_rank() -> int:
	var r := 1
	for x in c().rivals:
		if x.fame > fame():
			r += 1
	return r


static func log_msg(text: String) -> void:
	c().log.push_front("J%d : %s" % [c().day, text])
	if c().log.size() > 40:
		c().log.resize(40)


static func city_unlocked(ct: Dictionary) -> bool:
	var m := 0.8 if c().manager >= 3 else 1.0
	return fame() >= ct.fame * m


# =====================================================================
# Voyages
# =====================================================================

static func distance_km(a: String, b: String) -> float:
	if a == b:
		return 0.0
	return city(a).pos.distance_to(city(b).pos) * WORLD_KM


static func best_vehicle(a: String, b: String) -> Dictionary:
	var land: bool = city(a).region == city(b).region
	var best := {}
	for v in VEHICLES:
		if (v.id in c().vehicles or rented(v.id)) and (land or not v.land):
			if best.is_empty() or v.fatigue < best.fatigue:
				best = v
	return best


static func travel_plan(a: String, b: String) -> Dictionary:
	var km := distance_km(a, b)
	if km <= 0.0:
		return {"km": 0.0, "fatigue": 0.0, "cost": 0, "days": 0, "how": "Sur place"}
	var v := best_vehicle(a, b)
	var land: bool = city(a).region == city(b).region
	var fat: float
	var cost: float
	var how: String
	var speed: float
	if v.is_empty():
		if land:
			how = "Train"
			fat = 6.0 + km / 100.0 * 1.6
			cost = 40 + km * 0.15
			speed = 900.0
		else:
			how = "Avion (vol commercial)"
			fat = 18.0 + km / 1000.0 * 2.0
			cost = 300 + km * 0.08
			speed = 6000.0
	else:
		how = v.name
		fat = (6.0 + km / 100.0 * 1.6) * v.fatigue if v.land else (18.0 + km / 1000.0 * 2.0) * v.fatigue * 2.0
		cost = km * v.cost_km
		speed = v.speed
	cost *= travel_season()
	if has_team("tour"):
		fat *= 0.75
	fat *= 1.0 - 0.15 * skill("endurance")
	return {"km": km, "fatigue": fat, "cost": int(cost), "days": maxi(1, int(ceil(km / speed))) if km > 50 else 0, "how": how}


# =====================================================================
# Temps
# =====================================================================

static func advance_day(rest: bool) -> Array:
	var cr := c()
	var events := []
	cr.day += 1
	if rest:
		cr.fatigue = maxf(cr.fatigue - housing().rest, 0.0)
	else:
		cr.fatigue = maxf(cr.fatigue - housing().rest * 0.3, 0.0)
	if cr.burnout > 0:
		cr.burnout -= 1
	# Ecoutes des sorties
	var streams := 0
	for r in cr.releases:
		var age: int = cr.day - r.day
		var s := int(maxf(cr.fans, 50) * 0.06 * r.hype * exp(-age / 30.0) * (1.0 + housing().studio))
		r.streams += s
		streams += s
	cr.streams_week += streams
	Game.money += int(streams * 0.004)
	cr.fans += int(streams * 0.002)
	# Rivaux
	for x in cr.rivals:
		if randf() < 0.15:
			x.fame += int(x.growth * randf_range(0.0, 3.0))
	# Offres qui expirent / prises par un rival
	for o in cr.offers.duplicate():
		if o.day <= cr.day or randf() < 0.06:
			cr.offers.erase(o)
			if o.day > cr.day:
				var rv: Dictionary = cr.rivals[randi() % cr.rivals.size()]
				log_msg("%s a pris la date à %s." % [rv.name, city(o.city).name])
	# Dates manquees
	for b in cr.bookings.duplicate():
		if b.day < cr.day:
			cr.bookings.erase(b)
			Game.reputation = maxi(0, Game.reputation - 10)
			log_msg("Date manquée à %s : -10 réputation." % city(b.city).name)
			if b.has("tour") and cr.get("tour", {}).get("id", -1) == b.tour:
				cr.tour.streak = 0
				cr.tour.played += 1
			events.append("Tu as manqué ta date à %s (-10 réputation)." % city(b.city).name)
	if cr.day % 7 == 0:
		events.append_array(_week())
	if (cr.day - 1) % YEAR == 0 and cr.day > 1:
		events.append_array(awards())
	events.append_array(check_specials())
	events.append_array(inbox_day())
	health_day(rest)
	fans_day()
	events.append_array(check_moments())
	return events


static func _week() -> Array:
	var cr := c()
	var ev := []
	var cost: int = housing().rent
	for t in TEAM:
		if has_team(t.id):
			cost += t.salary
	Game.money -= cost
	if cost > 0:
		ev.append("Charges de la semaine (loyer + équipe) : -%d EUR" % cost)
	if Game.money < 0:
		for t in TEAM:
			cr.team[t.id] = false
		ev.append("Plus d'argent : ton équipe est partie.")
	ev.append("Écoutes de la semaine : %d" % cr.streams_week)
	cr.streams_week = 0
	gen_offers()
	_gen_sponsor_offers()
	ev.append_array(invest_week())
	ev.append_array(media_week())
	ev.append_array(nemesis_week())
	ev.append_array(remix_week())
	ev.append_array(tour_week())
	var li := label_week()
	if li > 0:
		ev.append("Revenus du label : +%d EUR" % li)
	if randf() < 0.45:
		cr.press = PRESS[randi() % PRESS.size()].duplicate(true)
		ev.append("Un journaliste veut t'interviewer (onglet Célébrité).")
	if randf() < 0.3 and fame() > 30:
		var near := _nearby_rival()
		_add_battle_offer(near)
		ev.append("%s te défie en battle ! (agenda)" % near.name)
	return ev


static func _nearby_rival() -> Dictionary:
	var best: Dictionary = c().rivals[0]
	for x in c().rivals:
		if absi(x.fame - fame()) < absi(best.fame - fame()):
			best = x
	return best


# =====================================================================
# Offres et dates
# =====================================================================

static func gen_offers() -> void:
	var cr := c()
	var mg: Dictionary = MANAGERS[cr.manager]
	var cities := CITIES.filter(func(x): return city_unlocked(x))
	var summer := season() == 1
	var winter := season() == 3
	var pool := Game.VENUES.filter(func(v): return not v.has("event_day") and fame() >= v.rep * 0.8 and city_unlocked(city(v.city)) and not v.id in cr.get("closed_venues", []))
	if pool.is_empty():
		pool = [Game.VENUES[0]]
	for k in mg.offers:
		var venues := pool
		if summer and randf() < 0.5:
			var ib := pool.filter(func(v): return v.city == "ibiza")
			if ib.size() > 0:
				venues = ib
		var v: Dictionary = venues[randi() % venues.size()]
		var ct := city(v.city)
		var fee := int(v.pay * ct.mult * mg.fee * randf_range(0.8, 1.2) * (1.0 + 0.08 * skill("nego")) * season_mult(ct.id))
		cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(3, 12), "city": ct.id, "venue": v.id, "fee": fee, "battle": {}})
		cr.next_id += 1
	# dates en b2b : 1 a 2 par semaine avec des DJ qui t'apprecient
	var mates: Array = dj_contacts().filter(func(x): return rel(x) >= 0)
	var nb := 1 + (1 if randf() < 0.5 else 0)
	for k2 in nb:
		if mates.is_empty():
			break
		var mate: Dictionary = mates[randi() % mates.size()]
		var v2: Dictionary = pool[randi() % pool.size()]
		var ct2 := city(v2.city)
		cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 12), "city": ct2.id, "venue": v2.id,
			"fee": int(v2.pay * ct2.mult * mg.fee * 1.3 * season_mult(ct2.id)), "battle": {}, "b2b": mate.name})
		cr.next_id += 1
	# set secret : tu joues sous le nom « Invite surprise »
	if fame() >= 100 and randf() < 0.25:
		var big2 := pool.duplicate()
		big2.sort_custom(func(a, b): return a.crowd + a.far > b.crowd + b.far)
		var vs2: Dictionary = big2[randi() % mini(5, big2.size())]
		var cts := city(vs2.city)
		cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 12), "city": cts.id, "venue": vs2.id,
			"fee": int(vs2.pay * cts.mult * mg.fee * 0.8), "battle": {}, "secret": true})
		cr.next_id += 1
	# set marathon (6 a 8 h) dans les clubs qui font des after sans fin
	var mpool := pool.filter(func(v): return v.id in ["berghain", "tresor", "bassiani", "fuse", "crossclub", "patrick"])
	if mpool.size() > 0 and fame() >= 40 and randf() < 0.3:
		var vm: Dictionary = mpool[randi() % mpool.size()]
		var ctm := city(vm.city)
		cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 12), "city": ctm.id, "venue": vm.id,
			"fee": int(vm.pay * ctm.mult * mg.fee * 3.0), "battle": {}, "marathon": true})
		cr.next_id += 1
	# b2b de prestige avec une star du Top 30
	if fame() >= 80 and randf() < 0.35:
		var stars: Array = top100().slice(0, 30).filter(func(x): return not x.me)
		var star := rival_by_name(stars[randi() % stars.size()].name)
		if not star.is_empty() and rel(star) > -20:
			var big := pool.duplicate()
			big.sort_custom(func(a, b): return a.pay > b.pay)
			var v3: Dictionary = big[randi() % mini(3, big.size())]
			var ct3 := city(v3.city)
			cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(5, 14), "city": ct3.id, "venue": v3.id,
				"fee": int(v3.pay * ct3.mult * mg.fee * 1.8), "battle": {}, "b2b": star.name, "star": true})
			cr.next_id += 1


static func _add_battle_offer(rv: Dictionary) -> void:
	var cr := c()
	var vs := Game.VENUES.filter(func(v): return not v.has("event_day") and fame() >= v.rep * 0.8)
	if vs.is_empty():
		vs = [Game.VENUES[0]]
	var v: Dictionary = vs[randi() % vs.size()]
	cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 10), "city": v.city, "venue": v.id, "fee": int(v.pay * 1.5), "battle": rv.duplicate()})
	cr.next_id += 1


static func accept(o: Dictionary) -> String:
	var cr := c()
	for b in cr.bookings:
		if b.day == o.day:
			return "Tu as déjà une date ce jour-là."
	cr.offers.erase(o)
	cr.bookings.append(o)
	cr.bookings.sort_custom(func(a, b): return a.day < b.day)
	log_msg("Date acceptée : %s, %s (J%d)." % [venue_by_id(o.venue).name, city(o.city).name, o.day])
	return ""


static func venue_by_id(id: String) -> Dictionary:
	for v in Game.VENUES:
		if v.id == id:
			return v
	return Game.VENUES[0]


static func weather_for(v: Dictionary) -> String:
	if not v.outdoor:
		return ""
	var r := randf()
	match season():
		0: return "pluie" if r < 0.35 else ""
		1: return "canicule" if r < 0.4 else ""
		2: return "pluie" if r < 0.35 else ("vent" if r < 0.6 else "")
		3: return "neige" if r < 0.5 else "froid"
	return ""


const WEATHER_MULT := {"": 1.0, "pluie": 0.9, "vent": 0.95, "canicule": 1.05, "neige": 0.85, "froid": 0.9}


## Prepare le contexte d'un set reserve (voyage compris). Renvoie {} si impossible.
static func go_to_booking(b: Dictionary) -> Dictionary:
	var cr := c()
	if cr.burnout > 0:
		return {"error": "Tu es en burn-out encore %d jours : repos obligatoire." % cr.burnout}
	var plan := travel_plan(cr.city, b.city)
	# avance le temps jusqu'au jour du set
	var events := []
	while cr.day + plan.days < b.day:
		events.append_array(advance_day(true))
	for k in plan.days:
		events.append_array(advance_day(false))
	if cr.day > b.day:
		return {"error": "Trop tard pour cette date."}
	Game.money -= plan.cost
	cr.fatigue = minf(cr.fatigue + plan.fatigue, 100.0)
	cr.city = b.city
	var v := venue_by_id(b.venue).duplicate()
	var att := 0
	if b.has("party"):
		att = party_attendance(b)
		v.crowd = mini(int(att * float(v.crowd) / v.get("eco", v.crowd)), 600)
		v.far = int(v.far * clampf(float(att) / v.get("eco", v.crowd), 0.2, 1.4))
	var w := weather_for(v)
	var ct := city(b.city)
	var b2b := {}
	if b.has("b2b"):
		b2b = rival_by_name(b.b2b)
	var grp := []
	for n in b.get("closing", []):
		var gx := rival_by_name(n)
		if not gx.is_empty():
			grp.append(gx)
	return {"attendance": att, "booking": b, "city": ct, "venue": v, "fee": b.fee, "weather": w, "taste": ct.taste, "travel": plan,
		"battle": b.battle, "events": events, "b2b": b2b, "b2b_group": grp}


static func gig_mult(ctx: Dictionary) -> float:
	var m := 1.0
	if has_team("lights"): m += 0.08
	if has_team("sound"): m += 0.08
	m += 0.04 * skill("showman")
	m *= 1.0 - c().fatigue / 220.0
	m *= WEATHER_MULT.get(ctx.get("weather", ""), 1.0)
	m *= 0.85 + 0.2 * health_score() / 100.0
	if ctx.has("city"):
		m *= 1.0 + minf(c().get("fanclubs", {}).get(ctx.city.id, 0) / 4000.0, 0.15)
	return m


## Calcule les gains apres un set de carriere. Renvoie les lignes a afficher.
static func complete_gig(res: Dictionary, ctx: Dictionary) -> Array:
	var cr := c()
	var lines := []
	var avg: float = res.avg
	var b: Dictionary = ctx.booking
	cr.bookings.erase(b)
	var fee := int(ctx.fee * clampf(avg / 60.0, 0.2, 1.8))
	if b.has("party"):
		var att: int = ctx.attendance
		var tickets: int = att * b.party.price
		var bar := att * 8
		lines.append("Ta soirée : %d entrées x %d EUR = %d EUR, bar %d EUR (dépenses %d EUR)" % [att, b.party.price, tickets, bar, b.party.cost])
		fee = tickets + bar
		if b.party.security < att / 60.0 and randf() < 0.5:
			fee -= 1500
			Game.reputation = maxi(0, Game.reputation - 5)
			lines.append("Incident : pas assez de sécurité ! Amende -1500 EUR, -5 réputation")
		lines.append("Bilan de la soirée : %+d EUR" % (fee - b.party.cost))
	# Moments uniques
	if b.has("moment"):
		lines.append_array(finish_moment(b.moment, avg))
	# Closing b2b
	if ctx.get("b2b_group", []).size() > 0:
		for gx in ctx.b2b_group:
			change_rel(rival_by_name(gx.name), 8 if avg >= 60.0 else -3)
		var cf := int(600 + 300 * ctx.b2b_group.size()) if avg >= 60.0 else 200
		cr.fans += cf
		lines.append("Closing en b2b à %d : +%d fans, relations %s" % [ctx.b2b_group.size() + 1, cf, "en hausse" if avg >= 60.0 else "en baisse"])
	# Marathon
	if res.get("marathon", false):
		var mrep := 20 if avg >= 60.0 else 6
		Game.reputation += mrep
		cr.fans += 700 if avg >= 60.0 else 150
		cr.fatigue = minf(cr.fatigue + 25.0, 100.0)
		lines.append("SET MARATHON terminé (fatigue finale %d %%) : +%d réputation. Tu es vidé (+25 fatigue)." % [int(res.get("m_fat", 0.0)), mrep])
		Game.unlock("marathon")
	# Fan-club local
	fanclub_after_gig(ctx.city.id, avg, lines)
	# Clip pour les reseaux
	add_clip(ctx.venue.name, avg, res.drops)
	# Rappel
	var enc: float = res.get("encore", -1.0)
	if enc >= 0.0:
		if enc >= 70.0:
			Game.reputation += 12
			cr.fans += 400
			fee = int(fee * 1.2)
			lines.append("RAPPEL LÉGENDAIRE (%.0f %%) : +12 réputation, +400 fans, cachet +20 %%" % enc)
		elif enc >= 50.0:
			Game.reputation += 5
			cr.fans += 150
			lines.append("Rappel réussi (%.0f %%) : +5 réputation, +150 fans" % enc)
		else:
			lines.append("Rappel un peu mou (%.0f %%)" % enc)
	# Tournee : bonus de serie
	if b.has("tour"):
		var tr: Dictionary = cr.get("tour", {})
		if tr.get("id", -1) == b.tour:
			tr.played += 1
			tr.streak += 1
			var tb := int(fee * 0.06 * tr.streak)
			fee += tb
			lines.append("Tournée « %s » : date %d/%d, série x%d (+%d EUR)" % [tr.name, tr.played, tr.total, tr.streak, tb])
			if tr.played >= tr.total:
				var big := 25 if tr.streak >= tr.total else 10
				Game.reputation += big
				cr.fans += 1500 if tr.streak >= tr.total else 500
				lines.append("TOURNÉE TERMINÉE%s : +%d réputation !" % [" SANS FAUTE" if tr.streak >= tr.total else "", big])
				Game.unlock("tour")
				cr.tour = {}
	if b.get("special", "") == "Boiler Room":
		var bf := int(800 + fame() * 4 * clampf(avg / 60.0, 0.3, 1.6))
		cr.fans += bf
		lines.append("Ton Boiler Room a été vu partout : +%d fans !" % bf)
	if b.has("special"):
		Game.reputation += 30 if b.special != "Set de légende" else 100
		lines.append("%s : +%d réputation !" % [b.special, 30 if b.special != "Set de légende" else 100])
		if b.special == "Set de légende" and avg >= 70.0:
			cr.legend_done = true
			Game.unlock("legend")
			lines.append("TU ES UNE LÉGENDE. Ta carrière est complète (tu peux continuer à jouer).")
	var cut := 0 if b.has("party") else int(fee * MANAGERS[cr.manager].cut)
	if not b.has("party"):
		lines.append("Cachet : +%d EUR" % fee)
	if cut > 0:
		lines.append("Part du manager : -%d EUR" % cut)
	var total := fee - cut
	# Sponsors
	for sp in cr.sponsor_active.duplicate():
		if avg >= sp.min:
			total += sp.pay
			lines.append("Sponsor %s : +%d EUR" % [sp.name, sp.pay])
		else:
			lines.append("Sponsor %s : énergie trop basse, contrat rompu !" % sp.name)
			cr.sponsor_active.erase(sp)
			continue
		sp.left -= 1
		if sp.left <= 0:
			cr.sponsor_active.erase(sp)
			lines.append("Contrat %s terminé." % sp.name)
	# Merch
	var crowd: int = ctx.venue.get("eco", ctx.venue.crowd)
	if ctx.get("attendance", 0) > 0:
		crowd = ctx.attendance
	var merch_total := 0
	for it in MERCH:
		var want := int(crowd * avg / 100.0 * 0.18 * (1.0 + cr.fans / 8000.0) * randf_range(0.6, 1.2))
		var sold := mini(want, cr.merch[it.id])
		cr.merch[it.id] -= sold
		merch_total += sold * it.price
	if merch_total > 0:
		total += merch_total
		lines.append("Merch vendu : +%d EUR" % merch_total)
	Game.money += total
	Game.total_earned += total
	# Fans et fatigue
	var fans := int(crowd * avg / 100.0 * (1.5 if has_team("cm") else 1.0) * (1.0 + fame() / 400.0) * (1.0 + 0.2 * skill("charisma")))
	if int(Game.avatar.get("mask", 0)) > 0:
		cr.mask_gigs = cr.get("mask_gigs", 0) + 1
		if cr.mask_gigs == 8:
			lines.append("Ton masque est devenu ta SIGNATURE : le public te reconnaît partout.")
		if cr.mask_gigs >= 8:
			fans = int(fans * 1.15)
	if b.get("secret", false):
		if res.get("revealed", false):
			Game.reputation += 15
			cr.fans += 1200
			lines.append("SET SECRET : la foule t'a reconnu, la vidéo de la révélation fait le tour du monde ! +15 réputation, +1200 fans")
		else:
			cr.fans += 300
			lines.append("Set secret : personne n'a deviné que c'était toi... (+300 fans quand même)")
	var pts := 1 + (1 if avg >= 70.0 else 0)
	cr.sp = skill_points() + pts
	lines.append("Points de compétence : +%d" % pts)
	cr.fans += fans
	lines.append("Nouveaux fans : +%d (total %d)" % [fans, cr.fans])
	cr.fatigue = minf(cr.fatigue + 15.0 * (1.0 - 0.15 * skill("endurance")), 100.0)
	if cr.fatigue >= 100.0:
		cr.burnout = 7
		cr.fatigue = 70.0
		lines.append("BURN-OUT ! 7 jours de repos obligatoires.")
		log_msg("Burn-out après le set de %s." % ctx.city.name)
	# B2B
	if not ctx.get("b2b", {}).is_empty():
		var px := rival_by_name(ctx.b2b.name)
		if not px.is_empty():
			var good := avg >= 60.0
			change_rel(px, 10 if good else -6)
			var bonus := int(px.fame * (0.25 if good else 0.08) * (2.0 if b.get("star", false) else 1.0))
			cr.fans += bonus
			px.fame += 4 if good else 0
			lines.append("B2B avec %s : %s (relation %s, +%d fans grâce à son public)" % [px.name, "le public a adoré !" if good else "pas votre meilleur set", rel_name(rel(px)), bonus])
	# Battle
	if not ctx.battle.is_empty():
		var rv: Dictionary = ctx.battle
		var rx := rival_by_name(rv.name)
		if not rx.is_empty():
			change_rel(rx, -8)
		if res.get("battle_win", false) and rv.name == cr.get("nemesis", ""):
			Game.reputation += 40
			cr.fans += 1500
			lines.append("REVANCHE ! Tu as écrasé ton ennemi juré %s : +40 réputation, +1500 fans" % rv.name)
			Game.unlock("nemesis")
			cr.nemesis = ""
			cr.nemesis_done = true
		if res.get("battle_win", false):
			Game.reputation += 15
			cr.fans += 300
			for x in cr.rivals:
				if x.name == rv.name:
					x.fame = maxi(0, x.fame - 30)
			lines.append("BATTLE GAGNÉE contre %s ! +15 réputation, +300 fans" % rv.name)
			log_msg("Battle gagnée contre %s." % rv.name)
		else:
			Game.reputation = maxi(0, Game.reputation - 5)
			lines.append("Battle perdue contre %s... -5 réputation" % rv.name)
			log_msg("Battle perdue contre %s." % rv.name)
	log_msg("Set à %s (%s) : %.0f %% d'énergie, +%d EUR." % [ctx.city.name, ctx.venue.name, avg, total])
	congrats_after_gig(ctx.venue.name, avg)
	cr.day += 1
	return lines


# =====================================================================
# Celebrite
# =====================================================================

static func answer_press(i: int) -> String:
	var cr := c()
	if cr.press.is_empty():
		return ""
	var a: Array = cr.press.a[i]
	Game.reputation = maxi(0, Game.reputation + a[1])
	cr.fans = maxi(0, cr.fans + a[2])
	cr.press = {}
	log_msg("Interview : %s" % a[3])
	return "%s  (%+d réputation, %+d fans)" % [a[3], a[1], a[2]]


static func top100() -> Array:
	var list := []
	for x in c().rivals:
		list.append({"name": x.name, "fame": x.fame, "me": false})
	list.append({"name": Game.dj_name, "fame": fame(), "me": true})
	list.sort_custom(func(a, b): return a.fame > b.fame)
	return list.slice(0, 100)


# =====================================================================
# Sorties
# =====================================================================

static func release(kind: String, tracks: Array, title: String) -> String:
	var rt: Dictionary = RELEASE_TYPES[kind]
	if Game.money < rt.cost:
		return "Pas assez d'argent."
	if tracks.size() < rt.tracks:
		return "Il faut au moins %d morceau(x)." % rt.tracks
	Game.money -= rt.cost
	var cr := c()
	var hype: float = rt.hype * (1.0 + housing().studio) * randf_range(0.8, 1.3)
	cr.releases.append({"title": title, "kind": kind, "tracks": tracks, "day": cr.day, "hype": hype, "streams": 0})
	for t in tracks:
		cr.released_tracks[t] = true
	cr.fans += int(50 * rt.hype)
	Game.reputation += int(3 * rt.hype)
	log_msg("Sortie : %s « %s »." % [rt.name, title])
	return ""


static func is_released(track_name: String) -> bool:
	return c().released_tracks.has(track_name)


static func charts() -> Array:
	var list := []
	var rng := RandomNumberGenerator.new()
	rng.seed = c().day / 7
	for k in 15:
		var rv: Dictionary = c().rivals[rng.randi() % 40]
		list.append({"title": "%s - %s" % [rv.name, ["Overdrive", "Black Room", "Sirens", "Concrete", "Pulse 160", "Darkness", "Stamina", "Rave Machine"][rng.randi() % 8]], "score": rng.randi_range(500, 40000) * (1.0 + rv.fame / 800.0), "me": false})
	for r in c().releases:
		var age: int = c().day - r.day
		list.append({"title": "%s - %s" % [Game.dj_name, r.title], "score": maxf(c().fans, 50) * 0.06 * r.hype * exp(-age / 30.0) * 7.0, "me": true})
	list.sort_custom(func(a, b): return a.score > b.score)
	return list.slice(0, 20)


# =====================================================================
# Sponsors, merch, achats
# =====================================================================

static func _gen_sponsor_offers() -> void:
	var cr := c()
	cr.sponsor_offers.clear()
	if cr.manager < 2 and randf() < 0.6:
		return
	for sp in SPONSORS:
		if fame() >= sp.fame and not cr.sponsor_active.any(func(x): return x.name == sp.name) and randf() < 0.5:
			var o: Dictionary = sp.duplicate()
			o.left = sp.gigs
			cr.sponsor_offers.append(o)


static func sign_sponsor(o: Dictionary) -> String:
	var cr := c()
	if cr.sponsor_active.size() >= 2:
		return "2 sponsors maximum."
	cr.sponsor_offers.erase(o)
	cr.sponsor_active.append(o)
	log_msg("Contrat signé avec %s." % o.name)
	return ""


static func buy_merch(id: String, qty: int) -> String:
	for it in MERCH:
		if it.id == id:
			var cost: int = it.cost * qty
			if Game.money < cost:
				return "Pas assez d'argent."
			Game.money -= cost
			c().merch[id] += qty
			return ""
	return ""


static func buy_vehicle(v: Dictionary) -> String:
	if v.id in c().vehicles:
		return ""
	if Game.money < v.price:
		return "Pas assez d'argent."
	Game.money -= v.price
	c().vehicles.append(v.id)
	log_msg("Achat : %s." % v.name)
	return ""


static func rented(id: String) -> bool:
	return c().get("rentals", {}).get(id, 0) >= c().day


static func rent_vehicle(v: Dictionary) -> String:
	var price := rent_price(v)
	if Game.money < price:
		return "Pas assez d'argent."
	Game.money -= price
	if not c().has("rentals"):
		c().rentals = {}
	c().rentals[v.id] = maxi(c().rentals.get(v.id, 0), c().day) + RENT_DAYS
	log_msg("Location : %s pour %d jours." % [v.name, RENT_DAYS])
	return ""


static func owns_house(id: String) -> bool:
	return id in c().get("owned_houses", [])


static func move_house(h: Dictionary) -> String:
	if h.has("buy"):
		if not owns_house(h.id):
			if Game.money < h.buy:
				return "Il faut %d EUR pour acheter." % h.buy
			Game.money -= h.buy
			if not c().has("owned_houses"):
				c().owned_houses = []
			c().owned_houses.append(h.id)
			log_msg("Achat : %s." % h.name)
		c().housing = h.id
		return ""
	var deposit: int = h.rent * 2
	if Game.money < deposit:
		return "Il faut %d EUR de caution." % deposit
	Game.money -= deposit
	c().housing = h.id
	log_msg("Nouveau logement : %s." % h.name)
	return ""


static func hire_manager(i: int) -> String:
	var m: Dictionary = MANAGERS[i]
	if fame() < m.fame:
		return "Réputation %d requise." % m.fame
	if Game.money < m.sign:
		return "Pas assez d'argent."
	Game.money -= m.sign
	c().manager = i
	log_msg("Nouveau manager : %s." % m.name)
	return ""


static func hire(t: Dictionary, on: bool) -> String:
	if on and fame() < t.fame:
		return "Réputation %d requise." % t.fame
	c().team[t.id] = on
	return ""


# =====================================================================
# v5 : competences, festivals annuels, set de legende, label, soirees, afterparty
# =====================================================================

const SKILLS := [
	{"id": "ear", "name": "Oreille d'or", "desc": "Tolérance de synchro plus large"},
	{"id": "trans", "name": "Maître des transitions", "desc": "+25 % de bonus par transition propre"},
	{"id": "drops", "name": "Roi du drop", "desc": "+20 % de bonus par drop"},
	{"id": "endurance", "name": "Endurance", "desc": "-15 % de fatigue (sets et voyages)"},
	{"id": "showman", "name": "Showman", "desc": "+4 % d'énergie gagnée"},
	{"id": "charisma", "name": "Charisme", "desc": "+20 % de fans gagnés"},
	{"id": "nego", "name": "Négociateur", "desc": "+8 % sur les cachets"},
]
const SKILL_MAX := 3
const YEAR := 112

const AFTER := [
	{"t": "Un producteur te propose une collab en studio.", "c": [["Accepter (+300 fans, +10 fatigue)", {"fans": 300, "fatigue": 10}], ["Refuser poliment", {}]]},
	{"t": "Afterparty jusqu'à l'aube avec les fans !", "c": [["Faire la fête (+200 fans, +5 réputation, +25 fatigue)", {"fans": 200, "rep": 5, "fatigue": 25}], ["Rentrer dormir (-15 fatigue)", {"fatigue": -15}]]},
	{"t": "Un jeune DJ te donne sa démo : elle est incroyable.", "c": [["L'écouter et le recommander (+5 réputation)", {"rep": 5, "demo": true}], ["La mettre dans ta poche", {}]]},
	{"t": "Ta valise a disparu à l'hôtel...", "c": [["Racheter tes affaires (-400 EUR)", {"money": -400}], ["Faire avec (+10 fatigue)", {"fatigue": 10}]]},
	{"t": "Une influenceuse veut filmer une story avec toi.", "c": [["Go ! (+500 fans)", {"fans": 500}], ["Pas ce soir (+5 réputation chez les puristes)", {"rep": 5}]]},
	{"t": "Le patron du club t'invite à revenir.", "c": [["Signer une future date", {"offer": true}], ["On verra", {}]]},
	{"t": "Une marque t'aborde au bar.", "c": [["Écouter sa proposition", {"sponsor": true}], ["Pas intéressé", {}]]},
	{"t": "Calme plat : tu rentres directement.", "c": [["Dormir (-20 fatigue)", {"fatigue": -20}]]},
]


static func skill(id: String) -> int:
	return c().get("skills", {}).get(id, 0)


static func skill_points() -> int:
	return c().get("sp", 0)


static func up_skill(id: String) -> String:
	var cr := c()
	if not cr.has("skills"):
		cr.skills = {}
	if skill_points() <= 0:
		return "Pas de point de compétence."
	if skill(id) >= SKILL_MAX:
		return "Niveau maximum atteint."
	cr.skills[id] = skill(id) + 1
	cr.sp = skill_points() - 1
	return ""


static func year_day() -> int:
	return (c().day - 1) % YEAR + 1


static func check_specials() -> Array:
	## Festivals annuels (top 20) et set de legende (n°1 mondial)
	var cr := c()
	var ev := []
	var year := int((cr.day - 1) / YEAR)
	if not cr.has("fest_done"):
		cr.fest_done = {}
	for f in Game.VENUES:
		if not f.has("event_day"):
			continue
		var key := "%s_%d" % [f.id, year]
		var until: int = f.event_day - year_day()
		var ok: bool = fame() >= f.rep * 0.9 and (f.id != "arena" or world_rank() <= 20)
		if until > 2 and until <= 21 and ok and not cr.fest_done.has(key):
			cr.fest_done[key] = true
			var fo := {"id": cr.next_id, "day": cr.day + until, "city": f.city, "venue": f.id, "fee": f.pay, "battle": {}, "special": f.name}
			if randf() < 0.6:
				var tops: Array = top100().slice(0, 40).filter(func(x): return not x.me)
				tops.shuffle()
				var grp := []
				for x in tops.slice(0, randi_range(2, 3)):
					grp.append(x.name)
				fo.closing = grp
				fo.fee = int(f.pay * 1.5)
			cr.offers.append(fo)
			cr.next_id += 1
			if fo.has("closing"):
				ev.append("Tu es invité au CLOSING de %s en b2b à %d avec %s (J%d) !" % [f.name, fo.closing.size() + 1, ", ".join(fo.closing), cr.day + until])
			else:
				ev.append("Tu es invité à %s (J%d) !" % [f.name, cr.day + until])
	if world_rank() == 1 and not cr.get("legend_offered", false):
		cr.legend_offered = true
		cr.offers.append({"id": cr.next_id, "day": cr.day + 10, "city": "amsterdam", "venue": "arena", "fee": 30000, "battle": {}, "special": "Set de légende"})
		cr.next_id += 1
		ev.append("Tu es n°1 mondial : le SET DE LÉGENDE t'attend au stade (J%d) !" % (cr.day + 10))
	return ev


static func afterparty() -> Dictionary:
	return AFTER[randi() % AFTER.size()]


static func apply_after(ch: Dictionary) -> String:
	var cr := c()
	var out := []
	if ch.has("fans"):
		cr.fans = maxi(0, cr.fans + ch.fans)
	if ch.has("rep"):
		Game.reputation = maxi(0, Game.reputation + ch.rep)
	if ch.has("fatigue"):
		cr.fatigue = clampf(cr.fatigue + ch.fatigue, 0.0, 100.0)
	if ch.has("money"):
		Game.money += ch.money
	if ch.get("demo", false):
		if not cr.has("demos"):
			cr.demos = []
		var r := RandomNumberGenerator.new()
		r.randomize()
		var n: String = (SYLL[r.randi() % SYLL.size()] + SYLL[r.randi() % SYLL.size()]).to_upper()
		cr.demos.append({"name": n, "fame": r.randi_range(10, 60), "talent": r.randf_range(0.8, 1.6)})
		out.append("%s rejoint ta liste de talents (label)." % n)
	if ch.get("offer", false):
		gen_offers()
		out.append("Nouvelles offres dans l'agenda.")
	if ch.get("sponsor", false):
		var ok := SPONSORS.filter(func(s): return fame() >= s.fame * 0.7)
		if ok.size() > 0:
			var o: Dictionary = ok[randi() % ok.size()].duplicate()
			o.left = o.gigs
			cr.sponsor_offers.append(o)
			out.append("Offre de sponsor : %s." % o.name)
	return " ".join(out)


# ---------- Label ----------

const LABEL_PRICE := 20000
const LABEL_FAME := 250


static func label() -> Dictionary:
	var cr := c()
	if not cr.has("label"):
		cr.label = {"owned": false, "name": "", "artists": [], "income": 0}
	return cr.label


static func found_label(name: String) -> String:
	if fame() < LABEL_FAME:
		return "Réputation %d requise." % LABEL_FAME
	if Game.money < LABEL_PRICE:
		return "Il faut %d EUR." % LABEL_PRICE
	Game.money -= LABEL_PRICE
	var l := label()
	l.owned = true
	l.name = name if name != "" else Game.dj_name.to_upper() + " RECORDS"
	log_msg("Label fondé : %s." % l.name)
	return ""


static func sign_artist(a: Dictionary) -> String:
	var l := label()
	var cost := int(a.fame * 15 + 500)
	if Game.money < cost:
		return "Il faut %d EUR." % cost
	if l.artists.size() >= 6:
		return "6 artistes maximum."
	Game.money -= cost
	l.artists.append({"name": a.name, "fame": a.fame, "talent": a.get("talent", 1.0), "releases": 0})
	var cr := c()
	if cr.has("demos"):
		cr.demos = cr.demos.filter(func(d): return d.name != a.name)
	log_msg("%s signe sur %s." % [a.name, l.name])
	return ""


static func artist_release(a: Dictionary) -> String:
	if Game.money < 600:
		return "Il faut 600 EUR."
	Game.money -= 600
	var gain := int((a.fame * 20 + 800) * a.talent * randf_range(0.6, 1.6))
	var share := int(gain * 0.4)
	Game.money += share
	label().income += share
	a.fame += int(10 * a.talent)
	a.releases += 1
	Game.reputation += 1
	return "Sortie de %s : %d EUR de part du label, %s gagne en notoriété." % [a.name, share, a.name]


static func label_week() -> int:
	var l := label()
	if not l.owned:
		return 0
	var total := 0
	for a in l.artists:
		total += int((a.fame * 3 + 100) * a.talent * randf_range(0.5, 1.2) * 0.4)
		a.fame += int(randf() * 3 * a.talent)
	Game.money += total
	l.income += total
	return total


# ---------- Soirees perso ----------

static func plan_party(city_id: String, venue_id: String, price: int, security: int, promo: int, day: int, partner := "") -> String:
	var v := venue_by_id(venue_id)
	var rent := int(v.pay * 0.9 * city(city_id).mult)
	var cost := rent + security * 150 + promo
	var px := rival_by_name(partner) if partner != "" else {}
	if not px.is_empty():
		if rel(px) < 10:
			return "%s refuse : votre relation n'est pas assez bonne." % px.name
		cost += b2b_fee(px)
	if Game.money < cost:
		return "Il faut %d EUR (salle %d + sécurité %d + promo %d)." % [cost, rent, security * 150, promo]
	for b in c().bookings:
		if b.day == day:
			return "Tu as déjà une date ce jour-là."
	Game.money -= cost
	var cr := c()
	cr.bookings.append({"id": cr.next_id, "day": day, "city": city_id, "venue": venue_id, "fee": 0, "battle": {},
		"party": {"price": price, "security": security, "promo": promo, "cost": cost}})
	if not px.is_empty():
		cr.bookings[-1].b2b = px.name
	cr.next_id += 1
	cr.bookings.sort_custom(func(a, b): return a.day < b.day)
	log_msg("Soirée organisée à %s (J%d)." % [city(city_id).name, day])
	return ""


static func party_attendance(b: Dictionary) -> int:
	var p: Dictionary = b.party
	var v := venue_by_id(b.venue)
	var pfame := 0.0
	if b.has("b2b"):
		pfame = float(rival_by_name(b.b2b).get("fame", 0))
	var demand: float = (c().fans * 0.05 + fame() * 0.8 + pfame * 0.6 + 20) * (1.0 + p.promo / 1500.0) * clampf(1.7 - p.price / 35.0, 0.15, 1.7) * city(b.city).mult
	return clampi(int(demand), 5, int(v.get("eco", v.crowd) * 1.4))


# ---------- Investissements ----------

static func buy_invest(it: Dictionary) -> String:
	if Game.money < it.price:
		return "Pas assez d'argent."
	Game.money -= it.price
	if not c().has("invest"):
		c().invest = []
	c().invest.append({"id": it.id, "name": it.name, "price": it.price, "earned": 0})
	log_msg("Investissement : %s." % it.name)
	return ""


static func sell_invest(inv: Dictionary) -> String:
	var back := int(inv.price * (0.95 if inv.id == "immo" else 0.8))
	Game.money += back
	c().invest.erase(inv)
	log_msg("Revente : %s (+%d EUR)." % [inv.name, back])
	return ""


static func stocks_buy(amount: int) -> String:
	if Game.money < amount:
		return "Pas assez d'argent."
	Game.money -= amount
	c().stocks = float(c().get("stocks", 0.0)) + amount
	return ""


static func stocks_sell() -> String:
	var v := int(c().get("stocks", 0.0))
	Game.money += v
	c().stocks = 0.0
	return "Actions revendues : +%d EUR" % v


static func invest_week() -> Array:
	var cr := c()
	var ev := []
	var total := 0
	for inv in cr.get("invest", []):
		var g := 0
		match inv.id:
			"bar":
				g = randi_range(450, 900) if randf() > 0.12 else -1500
			"festshare":
				g = 3500 if season() == 1 else 0
			"immo":
				g = 700
			"club":
				g = randi_range(-2000, 6000)
				cr.fans += 120
		inv.earned += g
		total += g
	if total != 0:
		Game.money += total
		ev.append("Investissements : %+d EUR" % total)
	if cr.get("stocks", 0.0) > 0.0:
		var r := randf_range(-0.06, 0.07)
		cr.stocks = float(cr.stocks) * (1.0 + r)
		ev.append("Actions : %+.1f %% (valeur %d EUR)" % [r * 100.0, int(cr.stocks)])
	return ev


# ---------- Relations entre DJ, collabs, b2b ----------

static func rel(x: Dictionary) -> int:
	return int(x.get("rel", 0))


static func rel_name(r: int) -> String:
	if r <= -40: return "Ennemi"
	if r < -10: return "Rival"
	if r < 20: return "Neutre"
	if r < 60: return "Pote"
	return "Ami proche"


static func change_rel(x: Dictionary, d: int) -> void:
	x.rel = clampi(rel(x) + d, -100, 100)


static func rival_by_name(n: String) -> Dictionary:
	for x in c().rivals:
		if x.name == n:
			return x
	return {}


## DJ a cote de toi au classement + tes amis
static func dj_contacts() -> Array:
	var near: Array = c().rivals.duplicate()
	near.sort_custom(func(a, b): return absi(a.fame - fame()) < absi(b.fame - fame()))
	var out: Array = near.slice(0, 12)
	for x in c().rivals:
		if rel(x) >= 20 and not x in out:
			out.append(x)
	out.sort_custom(func(a, b): return a.fame > b.fame)
	return out


static func contact(x: Dictionary, dinner: bool) -> String:
	if x.get("contact_day", -1) == c().day:
		return "Tu as déjà contacté %s aujourd'hui." % x.name
	var cost := 300 if dinner else 0
	if Game.money < cost:
		return "Pas assez d'argent."
	Game.money -= cost
	x.contact_day = c().day
	# un DJ beaucoup plus connu que toi est moins facile a approcher
	var ease := clampf(1.2 - float(x.fame - fame()) / 800.0, 0.3, 1.3)
	var d := int(randi_range(3, 10) * ease) + (10 if dinner else 0)
	if randf() < 0.12 and not dinner:
		d = -5
	change_rel(x, d)
	return "%s : relation %+d (%s)" % [x.name, d, rel_name(rel(x))]


static func b2b_fee(x: Dictionary) -> int:
	return int(200 + x.fame * 3)


static func collab(x: Dictionary, track: String, title: String) -> String:
	if rel(x) < 20:
		return "%s n'est pas assez proche de toi (il faut être Pote)." % x.name
	var cost := 1500
	if Game.money < cost:
		return "Il faut %d EUR (studio + mixage)." % cost
	Game.money -= cost
	var cr := c()
	var hype: float = (1.5 + x.fame / 400.0) * (1.0 + housing().studio) * randf_range(0.8, 1.3)
	cr.releases.append({"title": title + " (avec " + x.name + ")", "kind": "collab", "tracks": [track], "day": cr.day, "hype": hype, "streams": 0})
	cr.released_tracks[track] = true
	var gain := int(80 + x.fame * 0.3)
	cr.fans += gain
	Game.reputation += 5 + int(x.fame / 150)
	x.fame += int(fame() * 0.05) + 5
	change_rel(x, 8)
	log_msg("Collab avec %s : « %s »." % [x.name, title])
	return "Collab « %s » avec %s sortie : +%d fans !" % [title, x.name, gain]


# =====================================================================
# v9 : economie de saison, tournees, medias, Top 100 annuel, ennemi jure, remixes
# =====================================================================

## Cachets selon la saison : Ibiza flambe l'ete et s'effondre l'hiver, les clubs paient plus en hiver
static func season_mult(city_id: String) -> float:
	var se := season()
	if city_id == "ibiza":
		return [0.9, 1.7, 0.8, 0.5][se]
	if city_id in ["tokyo", "berlin", "london", "tbilisi", "brussels"]:
		return [1.0, 0.9, 1.05, 1.2][se]
	return [1.0, 1.05, 1.0, 1.1][se]


## Prix des transports : haute saison l'ete, fetes en hiver
static func travel_season() -> float:
	return [1.0, 1.3, 0.95, 1.15][season()]


static func season_info() -> String:
	return ["Printemps : économie normale, festival Nuits Sonores en mai",
		"Été : saison d'Ibiza (cachets x1,7), festivals, voyages +30 %",
		"Automne : saison des clubs, voyages moins chers",
		"Hiver : les clubs paient plus, Ibiza est morte, voyages +15 %"][season()]


# ---------- Tournees ----------

static func tour_week() -> Array:
	var cr := c()
	if not cr.get("tour", {}).is_empty() or not cr.get("tour_offer", {}).is_empty():
		return []
	if fame() < 60 or randf() > 0.35:
		return []
	var regions := {}
	for ct in CITIES:
		if city_unlocked(ct):
			regions[ct.region] = true
	var reg: String = regions.keys()[randi() % regions.size()]
	var cities := CITIES.filter(func(x): return x.region == reg and city_unlocked(x))
	var dates := []
	var start: int = cr.day + 6
	for k in 10:
		var ct: Dictionary = cities[randi() % cities.size()]
		var vs := Game.VENUES.filter(func(v): return v.city == ct.id and not v.has("event_day") and fame() >= v.rep * 0.7)
		if vs.is_empty():
			vs = Game.VENUES.filter(func(v): return not v.has("event_day") and fame() >= v.rep * 0.7 and city(v.city).region == reg)
		if vs.is_empty():
			return []
		var v: Dictionary = vs[randi() % vs.size()]
		dates.append({"day": start + k * 2, "city": v.city, "venue": v.id, "fee": int(v.pay * city(v.city).mult * MANAGERS[cr.manager].fee * 1.1)})
	var names := {"eu": "European Rave Tour", "us": "American Warehouse Tour", "asia": "Asia Hard Tour", "sa": "Latin Storm Tour"}
	cr.tour_offer = {"name": names.get(reg, "World Tour"), "dates": dates}
	return ["Ton manager te propose une tournée : « %s », 10 dates (agenda)." % cr.tour_offer.name]


static func accept_tour() -> String:
	var cr := c()
	var off: Dictionary = cr.get("tour_offer", {})
	if off.is_empty():
		return ""
	for d in off.dates:
		for b in cr.bookings:
			if b.day == d.day:
				return "Conflit : tu as déjà une date le J%d." % d.day
	var id: int = cr.next_id
	cr.next_id += 1
	for d in off.dates:
		cr.bookings.append({"id": cr.next_id, "day": d.day, "city": d.city, "venue": d.venue, "fee": d.fee, "battle": {}, "tour": id})
		cr.next_id += 1
	cr.bookings.sort_custom(func(a, b): return a.day < b.day)
	cr.tour = {"id": id, "name": off.name, "total": off.dates.size(), "played": 0, "streak": 0}
	cr.tour_offer = {}
	log_msg("Tournée acceptée : %s." % cr.tour.name)
	return ""


static func decline_tour() -> String:
	c().tour_offer = {}
	return ""


# ---------- Medias : radio, tele, streams ----------

const MEDIA := [
	{"id": "radiofg", "name": "Radio FG (mix d'une heure)", "fame": 30, "fans": 300, "rep": 3},
	{"id": "hor", "name": "HÖR Berlin (live stream)", "fame": 80, "fans": 900, "rep": 6},
	{"id": "boiler", "name": "Boiler Room (set filmé)", "fame": 120, "fans": 0, "rep": 0},
	{"id": "arte", "name": "Arte Concert (reportage)", "fame": 180, "fans": 2000, "rep": 10},
	{"id": "bbc", "name": "BBC Radio 1 Essential Mix", "fame": 280, "fans": 4000, "rep": 18},
	{"id": "mixmag", "name": "Couverture de Mixmag", "fame": 380, "fans": 6000, "rep": 25},
]


static func media_week() -> Array:
	var cr := c()
	if not cr.get("media_offer", {}).is_empty() or randf() > 0.4:
		return []
	var ok := MEDIA.filter(func(m): return fame() >= m.fame and not m.id in cr.get("media_done", []))
	if ok.is_empty():
		return []
	var m: Dictionary = ok[randi() % ok.size()]
	cr.media_offer = m.duplicate()
	return ["Invitation média : %s ! (onglet Célébrité)" % m.name]


static func accept_media() -> String:
	var cr := c()
	var m: Dictionary = cr.get("media_offer", {})
	if m.is_empty():
		return ""
	cr.media_offer = {}
	if not cr.has("media_done"):
		cr.media_done = []
	if m.id != "radiofg" and m.id != "hor":
		cr.media_done.append(m.id)
	if m.id == "boiler":
		var vs := Game.VENUES.filter(func(v): return v.city == cr.city and not v.has("event_day"))
		if vs.is_empty():
			vs = [Game.VENUES[0]]
		var v: Dictionary = vs[0]
		cr.bookings.append({"id": cr.next_id, "day": cr.day + 3, "city": v.city, "venue": v.id, "fee": 500, "battle": {}, "special": "Boiler Room"})
		cr.next_id += 1
		cr.bookings.sort_custom(func(a, b): return a.day < b.day)
		return "Boiler Room calé dans 3 jours à %s : joue bien, le monde entier regarde !" % city(v.city).name
	var bonus := int(m.fans * (1.0 + fame() / 1000.0))
	cr.fans += bonus
	Game.reputation += m.rep
	cr.fatigue = minf(cr.fatigue + 8.0, 100.0)
	log_msg("Média : %s (+%d fans)." % [m.name, bonus])
	return "%s : +%d fans, +%d réputation" % [m.name, bonus, m.rep]


# ---------- Top 100 annuel ----------

static func awards() -> Array:
	var cr := c()
	var year := int((cr.day - 2) / YEAR) + 1
	var r := world_rank()
	var prize := 0
	var rep := 0
	if r == 1:
		prize = 100000
		rep = 100
	elif r <= 10:
		prize = 30000
		rep = 40
	elif r <= 50:
		prize = 10000
		rep = 15
	elif r <= 100:
		prize = 3000
		rep = 5
	Game.money += prize
	Game.reputation += rep
	if not cr.has("awards"):
		cr.awards = []
	cr.awards.append({"year": year, "rank": r})
	if r <= 100:
		Game.unlock("top100")
	log_msg("Top 100 DJ Mag, année %d : #%d." % [year, r])
	var top := top100().slice(0, 3)
	var podium := ", ".join(top.map(func(x): return x.name))
	if r <= 100:
		return ["CÉRÉMONIE DJ MAG TOP 100 (année %d) : tu es classé #%d ! Prix : +%d EUR, +%d réputation. Podium : %s" % [year, r, prize, rep, podium]]
	return ["CÉRÉMONIE DJ MAG TOP 100 (année %d) : tu n'es pas dans le classement (#%d). Podium : %s" % [year, r, podium]]


# ---------- Ennemi jure ----------

static func nemesis_week() -> Array:
	var cr := c()
	var ev := []
	if cr.get("nemesis", "") == "":
		if cr.get("nemesis_done", false) or fame() < 50 or randf() > 0.25:
			return []
		var cands: Array = c().rivals.filter(func(x): return rel(x) <= 5 and absi(x.fame - fame()) < 300)
		if cands.is_empty():
			return []
		var x: Dictionary = cands[randi() % cands.size()]
		cr.nemesis = x.name
		x.rel = -60
		return ["%s t'a clashé publiquement : c'est la guerre. Il devient ton ENNEMI JURÉ." % x.name]
	var nx := rival_by_name(cr.nemesis)
	if nx.is_empty():
		cr.nemesis = ""
		return []
	var r := randf()
	if r < 0.3:
		Game.reputation = maxi(0, Game.reputation - 3)
		cr.fans += 60
		ev.append("%s se moque de toi sur les réseaux (-3 réputation, mais +60 fans curieux)." % nx.name)
	elif r < 0.55:
		if cr.offers.size() > 0:
			var o: Dictionary = cr.offers[randi() % cr.offers.size()]
			cr.offers.erase(o)
			ev.append("%s a volé ta date à %s !" % [nx.name, city(o.city).name])
		elif cr.bookings.size() > 0:
			cr.bookings[0].sabotage = true
			ev.append("Rumeur : %s prépare un sabotage pendant ta prochaine date..." % nx.name)
	elif r < 0.8:
		var vs := Game.VENUES.filter(func(v): return not v.has("event_day") and fame() >= v.rep * 0.8)
		if vs.size() > 0:
			var v: Dictionary = vs[randi() % vs.size()]
			cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 9), "city": v.city, "venue": v.id, "fee": int(v.pay * 2.0), "battle": nx.duplicate()})
			cr.next_id += 1
			ev.append("REVANCHE : %s te défie en battle (agenda). Gagne pour en finir !" % nx.name)
	return ev


# ---------- Remixes ----------

static func remix_week() -> Array:
	var cr := c()
	if not cr.get("remix_req", {}).is_empty():
		if cr.remix_req.deadline < cr.day:
			var x := rival_by_name(cr.remix_req.from)
			if not x.is_empty():
				change_rel(x, -8)
			var msg: String = "Tu n'as pas livré le remix pour %s à temps (relation -8)." % cr.remix_req.from
			cr.remix_req = {}
			return [msg]
		return []
	if fame() < 40 or randf() > 0.35:
		return []
	var pool: Array = c().rivals.filter(func(x): return x.fame > fame() * 0.6)
	if pool.is_empty():
		return []
	var x: Dictionary = pool[randi() % pool.size()]
	var leads := ["acid", "hoover", "screech", "none"]
	var words := ["Warehouse", "Riot", "Pressure", "Concrete", "Sirens", "Bunker", "Voltage", "Rave Tool", "Darkness", "Shock"]
	var title: String = words[randi() % words.size()] + " " + str(randi_range(1, 99))
	cr.remix_req = {"from": x.name, "title": title, "want": {"lead": leads[randi() % leads.size()], "bpm": float(randi_range(148, 162))},
		"fee": int(400 + x.fame * 4), "deadline": cr.day + 14}
	return ["%s te demande un remix de « %s » (studio, 14 jours)." % [x.name, title]]


static func deliver_remix(q: int) -> String:
	var cr := c()
	var rq: Dictionary = cr.get("remix_req", {})
	if rq.is_empty():
		return ""
	var pay := int(rq.fee * clampf(q / 70.0, 0.2, 1.6))
	Game.money += pay
	var x := rival_by_name(rq.from)
	if not x.is_empty():
		change_rel(x, int(q / 8.0) - 3)
	var fans := int(q * 4 + (x.get("fame", 0) * 0.15))
	cr.fans += fans
	cr.remix_req = {}
	Game.unlock("remix")
	log_msg("Remix livré pour %s (note %d/100, +%d EUR)." % [rq.from, q, pay])
	return "Remix livré à %s : note %d/100, +%d EUR, +%d fans" % [rq.from, q, pay, fans]


static func producer_bonus() -> int:
	return int(housing().studio * 20.0) + skill("drops") * 2


# ---------- Messages des autres DJ ----------

static func _msg_add(x: Dictionary, text: String, actions: Array) -> void:
	var cr := c()
	if not cr.has("inbox"):
		cr.inbox = []
	cr.inbox.push_front({"id": cr.next_id, "from": x.name, "text": text, "day": cr.day, "read": false, "actions": actions, "done": ""})
	cr.next_id += 1
	if cr.inbox.size() > 40:
		cr.inbox.resize(40)


static func unread() -> int:
	return c().get("inbox", []).filter(func(m): return not m.read).size()


static func inbox_day() -> Array:
	var cr := c()
	if randf() > 0.4 or cr.rivals.is_empty():
		return []
	var contacts := dj_contacts()
	var x: Dictionary = contacts[randi() % contacts.size()]
	if cr.get("nemesis", "") != "" and randf() < 0.25:
		x = rival_by_name(cr.nemesis)
	var r := rel(x)
	var city_name: String = city(cr.city).name
	if x.name == cr.get("nemesis", "") or r <= -40:
		var lines := ["Ton dernier set c'était du réchauffé. Retourne mixer dans ta chambre.",
			"Les gens viennent pour les lumières, pas pour toi.",
			"J'ai entendu ton morceau... t'as volé mon kick ?",
			"Profite tant que ça dure, je vais te passer devant au Top 100."]
		_msg_add(x, lines[randi() % lines.size()], [{"label": "Répondre sèchement", "kind": "clash_back"}, {"label": "Ignorer", "kind": "ignore_clash"}])
	elif r >= 20:
		var k := randi() % 4
		match k:
			0: _msg_add(x, "Yo ! Ça te dit qu'on fasse un b2b ensemble bientôt ? J'ai une date qui serait parfaite.", [{"label": "Carrément !", "kind": "b2b_offer"}, {"label": "Pas cette fois", "kind": "decline_soft"}])
			1: _msg_add(x, "Je fais une after chez moi après mon set ce week-end, passe !", [{"label": "J'arrive", "kind": "party"}, {"label": "Je suis crevé", "kind": "decline_soft"}])
			2: _msg_add(x, "Je t'envoie mon nouveau track en exclu, dis-moi si tu le joues", [{"label": "Je le joue ce week-end", "kind": "support"}, {"label": "Merci !", "kind": "thanks"}])
			_: _msg_add(x, "On devrait vraiment produire un morceau ensemble. Passe au studio quand tu veux (onglet DJ et collabs).", [{"label": "Grave, on s'organise", "kind": "thanks"}])
	else:
		var k2 := randi() % 4
		match k2:
			0: _msg_add(x, "Salut ! Gros respect pour ce que tu fais en ce moment. Tu passes souvent à %s ?" % city_name, [{"label": "Merci, à bientôt !", "kind": "thanks"}, {"label": "Ignorer", "kind": "ignore"}])
			1: _msg_add(x, "Question de pro : tu calerais comment un track à 160 BPM sur un 150 ? Je galère.", [{"label": "Donner des conseils", "kind": "advice"}, {"label": "Débrouille-toi", "kind": "rude"}])
			2: _msg_add(x, "Tu pourrais partager mon dernier morceau ? Ça m'aiderait énormément.", [{"label": "Partager (-20 fans)", "kind": "share"}, {"label": "Non désolé", "kind": "decline_soft"}])
			_: _msg_add(x, "Je cherche quelqu'un pour un b2b à %s, ça t'intéresse ?" % city_name, [{"label": "Pourquoi pas", "kind": "b2b_offer"}, {"label": "Non merci", "kind": "decline_soft"}])
	return ["Nouveau message de %s (onglet Messages)." % x.name]


## Message de felicitations apres un set reussi
static func congrats_after_gig(venue_name: String, avg: float) -> void:
	if avg < 65.0 or randf() > 0.5:
		return
	var friends := dj_contacts().filter(func(x): return rel(x) >= 0)
	if friends.is_empty():
		return
	var x: Dictionary = friends[randi() % friends.size()]
	_msg_add(x, "J'ai vu des vidéos de ton set à %s, c'était énorme !" % venue_name, [{"label": "Merci frérot !", "kind": "thanks"}])


static func answer_msg(m: Dictionary, a: Dictionary) -> String:
	if String(a.kind).begins_with("fan_"):
		return answer_fan(m, a)
	var cr := c()
	m.read = true
	m.done = a.label
	var x := rival_by_name(m.from)
	if x.is_empty():
		return ""
	match a.kind:
		"thanks":
			change_rel(x, 3)
		"advice":
			change_rel(x, 7)
		"rude":
			change_rel(x, -8)
		"decline_soft":
			change_rel(x, -1)
		"ignore":
			pass
		"support":
			change_rel(x, 5)
			cr.fans += 40
		"share":
			change_rel(x, 9)
			cr.fans = maxi(0, cr.fans - 20)
		"party":
			change_rel(x, 8)
			cr.fatigue = minf(cr.fatigue + 12.0, 100.0)
			cr.fans += 80
			return "Grosse after chez %s : relation +8, +80 fans, mais +12 de fatigue." % x.name
		"clash_back":
			change_rel(x, -6)
			cr.fans += 90
			Game.reputation = maxi(0, Game.reputation - 1)
			return "Le clash fait le buzz : +90 fans, mais -1 réputation."
		"ignore_clash":
			Game.reputation += 1
			return "Tu restes classe : +1 réputation."
		"b2b_offer":
			change_rel(x, 4)
			var vs := Game.VENUES.filter(func(v): return not v.has("event_day") and fame() >= v.rep * 0.8)
			if vs.is_empty():
				vs = [Game.VENUES[0]]
			var v: Dictionary = vs[randi() % vs.size()]
			cr.offers.append({"id": cr.next_id, "day": cr.day + randi_range(4, 10), "city": v.city, "venue": v.id,
				"fee": int(v.pay * city(v.city).mult * 1.3), "battle": {}, "b2b": x.name})
			cr.next_id += 1
			return "B2B avec %s proposé à %s : accepte-le dans l'agenda." % [x.name, v.name]
	return ""


# ---------- Sante et hygiene de vie ----------

const DIETS := {"sain": {"name": "Alimentation saine", "cost": 25, "food": 1.5}, "normal": {"name": "Normale", "cost": 12, "food": 0.0}, "fastfood": {"name": "Fast-food", "cost": 8, "food": -2.0}}


static func health() -> Dictionary:
	var cr := c()
	if not cr.has("health"):
		cr.health = {"sleep": 70.0, "food": 60.0, "fitness": 40.0, "diet": "normal", "gym": false}
	return cr.health


static func health_score() -> float:
	var h := health()
	return (h.sleep + h.food + h.fitness) / 3.0


static func health_day(rest: bool) -> void:
	var h := health()
	var cr := c()
	# chaque jauge tend vers un niveau qui depend de tes habitudes
	var sleep_t: float = (85.0 if rest else 55.0) - cr.fatigue * 0.3
	h.sleep = clampf(h.sleep + (sleep_t - h.sleep) * 0.25, 0.0, 100.0)
	var d: Dictionary = DIETS.get(h.diet, DIETS.normal)
	var food_t: float = {"sain": 90.0, "normal": 60.0, "fastfood": 25.0}.get(h.diet, 60.0)
	h.food = clampf(h.food + (food_t - h.food) * 0.08, 0.0, 100.0)
	Game.money -= d.cost
	var fit_t: float = 85.0 if h.gym else 35.0
	h.fitness = clampf(h.fitness + (fit_t - h.fitness) * 0.03, 0.0, 100.0)
	if h.gym and cr.day % 7 == 0:
		Game.money -= 35
	# un corps en forme recupere mieux
	cr.fatigue = maxf(cr.fatigue - (health_score() - 50.0) / 25.0, 0.0)


static func health_action(kind: String) -> String:
	var h := health()
	var cr := c()
	match kind:
		"sleep":
			h.sleep = minf(h.sleep + 30.0, 100.0)
			cr.fatigue = maxf(cr.fatigue - 10.0, 0.0)
			advance_day(true)
			return "Grosse nuit de sommeil : sommeil +30, fatigue -10 (1 jour passe)."
		"sport":
			if cr.get("sport_day", -1) == cr.day:
				return "Tu as déjà fait du sport aujourd'hui."
			cr.sport_day = cr.day
			h.fitness = minf(h.fitness + 4.0, 100.0)
			cr.fatigue = minf(cr.fatigue + 4.0, 100.0)
			return "Séance de sport : forme +4, fatigue +4."
		"gym":
			h.gym = not h.gym
			return "Abonnement salle de sport %s (35 EUR/semaine)." % ("activé" if h.gym else "résilié")
		"check":
			return "Bilan : sommeil %d, alimentation %d, forme %d. Une bonne santé donne jusqu'à +5 %% d'énergie en set et récupère mieux la fatigue." % [int(h.sleep), int(h.food), int(h.fitness)]
	if DIETS.has(kind):
		h.diet = kind
		return "Régime : %s (%d EUR/jour)." % [DIETS[kind].name, DIETS[kind].cost]
	return ""


# ---------- Fans et fan-clubs ----------

static func fanclub_after_gig(city_id: String, avg: float, lines: Array) -> void:
	var cr := c()
	if not cr.has("fanclubs"):
		cr.fanclubs = {}
	var before: int = cr.fanclubs.get(city_id, 0)
	if avg >= 60.0:
		var add := int(20 + avg * 1.5 + cr.fans / 2000.0)
		cr.fanclubs[city_id] = before + add
		if before == 0 and before + add >= 50:
			lines.append("Des fans ont créé ton FAN-CLUB à %s !" % city(city_id).name)
		elif before + add >= 500 and before < 500:
			lines.append("Ton fan-club de %s dépasse 500 membres : ils mettent le feu à chacun de tes sets là-bas." % city(city_id).name)


static func fans_day() -> void:
	var cr := c()
	if cr.fans < 200 or randf() > 0.3:
		return
	var ct: String = city(cr.city).name
	var who := "Une fan de %s" % ct if randf() < 0.5 else "Un fan de %s" % ct
	var k := randi() % 4
	var fx := {"name": who}
	match k:
		0: _msg_add(fx, "Je t'ai reconnu dans la rue !! Je peux avoir une photo avec toi ?", [{"label": "Bien sûr !", "kind": "fan_photo"}, {"label": "Désolé, pas le temps", "kind": "fan_no"}])
		1: _msg_add(fx, "Tu peux me signer un autographe sur mon vinyle ? Je suis venu(e) à tous tes sets à %s." % ct, [{"label": "Signer", "kind": "fan_sign"}, {"label": "Pas maintenant", "kind": "fan_no"}])
		2: _msg_add(fx, "On voudrait créer un fan-club officiel à %s, tu nous donnes ta bénédiction ?" % ct, [{"label": "Avec plaisir (+fan-club)", "kind": "fan_club"}, {"label": "Non merci", "kind": "fan_no"}])
		_: _msg_add(fx, "Ton dernier set m'a littéralement changé la vie. Merci pour tout.", [{"label": "Répondre merci", "kind": "fan_thanks"}])


static func answer_fan(m: Dictionary, a: Dictionary) -> String:
	var cr := c()
	m.read = true
	m.done = a.label
	if not cr.has("fanclubs"):
		cr.fanclubs = {}
	match a.kind:
		"fan_photo":
			cr.fans += 25
			Game.reputation += 1
			return "La photo tourne sur les réseaux : +25 fans."
		"fan_sign":
			cr.fans += 15
			return "Un fan comblé : +15 fans."
		"fan_club":
			cr.fanclubs[cr.city] = cr.fanclubs.get(cr.city, 0) + 120
			cr.fans += 60
			return "Fan-club officiel à %s : +120 membres." % city(cr.city).name
		"fan_thanks":
			cr.fans += 5
		"fan_no":
			Game.reputation = maxi(0, Game.reputation - 1)
			return "Le fan est déçu (-1 réputation)."
	return ""


# ---------- Reseaux sociaux ----------

static func social() -> Dictionary:
	var cr := c()
	if not cr.has("social"):
		cr.social = {"followers": int(cr.fans * 1.5), "clips": [], "posts": [], "last_day": -1}
	return cr.social


static func add_clip(venue_name: String, avg: float, drops: int) -> void:
	var so := social()
	so.clips.push_front({"venue": venue_name, "q": avg, "drops": drops, "day": c().day, "posted": false})
	if so.clips.size() > 8:
		so.clips.resize(8)


const POST_TYPES := {
	"clip": {"name": "Clip du drop", "risk": 0.05, "need_clip": true},
	"studio": {"name": "Story en studio", "risk": 0.02, "need_clip": false},
	"date": {"name": "Annonce de tes dates", "risk": 0.0, "need_clip": false},
	"fun": {"name": "Vidéo humour backstage", "risk": 0.1, "need_clip": false},
	"clash": {"name": "Post provocateur", "risk": 0.45, "need_clip": false},
}


static func post(kind: String, clip_i := -1) -> String:
	var cr := c()
	var so := social()
	if so.last_day == cr.day:
		return "Tu as déjà posté aujourd'hui : l'algorithme n'aime pas le spam."
	var pt: Dictionary = POST_TYPES[kind]
	var q := 50.0
	var title: String = pt.name
	if pt.need_clip:
		if clip_i < 0 or clip_i >= so.clips.size():
			return "Choisis un clip."
		var cl: Dictionary = so.clips[clip_i]
		if cl.posted:
			return "Ce clip a déjà été posté."
		cl.posted = true
		q = cl.q + cl.drops * 4.0
		title = "Clip de ton set à " + cl.venue
	elif kind == "studio":
		q = 45.0 + health().fitness * 0.1 + housing().studio * 40.0
	elif kind == "date":
		q = 40.0 + cr.bookings.size() * 5.0
	elif kind == "fun":
		q = randf_range(30.0, 85.0)
	elif kind == "clash":
		q = randf_range(20.0, 100.0)
	so.last_day = cr.day
	var viral := randf() < clampf((q - 55.0) / 120.0, 0.02, 0.4)
	var views := int((so.followers * 0.3 + 200) * (q / 50.0) * (randf_range(8.0, 20.0) if viral else randf_range(0.7, 1.3)))
	var new_f := int(views * 0.04)
	so.followers += new_f
	cr.fans += int(new_f * 0.4)
	var rep := 1 if q >= 60.0 else 0
	var bad: bool = randf() < pt.risk
	var txt := "%s : %s vues, +%d abonnés" % [title, _k(views), new_f]
	if viral:
		rep += 5
		txt = "VIRAL ! " + txt
	if bad:
		rep -= 6
		txt += "  -  mais ça a créé une polémique (-6 réputation)"
	Game.reputation = maxi(0, Game.reputation + rep)
	if kind == "date":
		for b in cr.bookings:
			if b.has("party"):
				b.party.promo += 400
		txt += "  -  tes soirées gagnent en visibilité"
	so.posts.push_front({"day": cr.day, "text": txt})
	if so.posts.size() > 12:
		so.posts.resize(12)
	if viral:
		Game.unlock("viral")
	return txt


static func _k(n: int) -> String:
	if n >= 1000000:
		return "%.1f M" % (n / 1000000.0)
	if n >= 1000:
		return "%.1f k" % (n / 1000.0)
	return str(n)


# ---------- Moments uniques scenarises ----------

const MOMENTS := {
	"berghain_door": {"title": "LA PORTE DU BERGHAIN",
		"intro": "4 h du matin. Une file de 300 mètres devant la centrale. Le videur, tatoué jusqu'au visage, te fixe sans un mot. Ton nom n'apparaît pas sur sa tablette...",
		"choices": [["Rester calme et lui montrer ton contrat sur ton téléphone", "calm"], ["Insister : « C'est moi qui joue ce soir ! »", "push"], ["Appeler ton manager", "call"]]},
	"last_night": {"title": "LA DERNIÈRE NUIT",
		"intro": "Le Printworks ferme définitivement ses portes après cette nuit. Les promoteurs t'ont choisi pour le dernier set de l'histoire du lieu. Dans la foule, des gens pleurent déjà. Joue comme si c'était la dernière fois.",
		"choices": [["Monter sur scène", "go"]]},
	"sunrise": {"title": "CLOSING AU LEVER DU SOLEIL",
		"intro": "Ton tout premier closing de festival en plein air. Le set se termine à l'aube : pendant que tu joues, le ciel va passer du noir à l'orange. 20 000 personnes vont voir le soleil se lever sur ta musique.",
		"choices": [["Monter sur scène", "go"]]},
	"homecoming": {"title": "RETOUR À LA MAISON",
		"intro": "Rex Club, Paris. Là où tout a commencé. Ce soir, ta famille et tes potes d'enfance sont au premier rang. Ta mère a même fait un t-shirt avec ton nom.",
		"choices": [["Leur faire un signe et commencer", "go"]]},
	"idol": {"title": "TON IDOLE",
		"intro": "Le n°1 mondial t'a envoyé un message il y a une semaine : « J'adore ce que tu fais, b2b au Gashouder ? » Tu as écouté ses sets en boucle quand tu débutais. Ce soir, vous partagez les platines.",
		"choices": [["Respirer un grand coup", "go"]]},
}


## Premier festival en plein air : le closing se termine au lever du soleil
static func tag_moments(b: Dictionary) -> void:
	var v := venue_by_id(b.venue)
	if not b.has("moment") and v.outdoor and v.has("event_day") and not moment_done("sunrise"):
		b.moment = "sunrise"


static func moment_done(id: String) -> bool:
	return id in c().get("moments_done", [])


static func _moment_offer(id: String, venue_id: String, fee_mult: float, extra := {}) -> String:
	var cr := c()
	var v := venue_by_id(venue_id)
	if cr.offers.any(func(o): return o.get("moment", "") == id) or cr.bookings.any(func(o): return o.get("moment", "") == id):
		return ""
	var o := {"id": cr.next_id, "day": cr.day + randi_range(5, 10), "city": v.city, "venue": v.id, "fee": int(v.pay * fee_mult), "battle": {}, "moment": id, "special": MOMENTS[id].title.capitalize()}
	o.merge(extra)
	cr.offers.append(o)
	cr.next_id += 1
	return "MOMENT UNIQUE : %s (agenda, J%d) !" % [MOMENTS[id].title, o.day]


static func check_moments() -> Array:
	var ev := []
	var r: String
	if not moment_done("last_night") and fame() >= 150 and randf() < 0.05:
		r = _moment_offer("last_night", "printworks", 3.0)
		if r != "": ev.append(r)
	if not moment_done("homecoming") and fame() >= 120 and world_rank() <= 60 and randf() < 0.05:
		r = _moment_offer("homecoming", "rex", 6.0)
		if r != "": ev.append(r)
	if not moment_done("idol") and world_rank() <= 15 and randf() < 0.06:
		var top: Dictionary = top100().filter(func(x): return not x.me)[0]
		r = _moment_offer("idol", "gashouder", 2.0, {"b2b": top.name})
		if r != "": ev.append(r)
	return ev


## Le joueur va jouer une date Berghain pour la 1re fois : on marque le moment
static func needs_door(b: Dictionary) -> bool:
	return b.venue == "berghain" and not moment_done("berghain_door")


static func door_choice(kind: String) -> Dictionary:
	var cr := c()
	if not cr.has("moments_done"):
		cr.moments_done = []
	cr.moments_done.append("berghain_door")
	match kind:
		"calm":
			Game.reputation += 3
			return {"text": "Le videur lit, hoche la tête, et s'écarte. « Viel Spaß. » Respect gagné (+3 réputation).", "prep": ""}
		"push":
			if randf() < 0.5:
				return {"text": "Il te laisse poireauter 40 minutes « pour t'apprendre la politesse ». Tu montes sur scène stressé : la foule part de plus bas.", "prep": "late"}
			return {"text": "Il éclate de rire : « Ok, ok, DJ. » Tu entres.", "prep": ""}
		_:
			return {"text": "Ton manager appelle le booker, qui descend te chercher en personne. Tout le monde dans la file te regarde passer.", "prep": "warm"}


static func finish_moment(id: String, avg: float) -> Array:
	var cr := c()
	if not cr.has("moments_done"):
		cr.moments_done = []
	if not id in cr.moments_done:
		cr.moments_done.append(id)
	Game.unlock("moment")
	var good := avg >= 65.0
	match id:
		"last_night":
			Game.reputation += 40 if good else 15
			cr.fans += 3000 if good else 800
			if not cr.has("closed_venues"):
				cr.closed_venues = []
			cr.closed_venues.append("printworks")
			return ["Les lumières se rallument une dernière fois. Le Printworks ferme pour toujours, et c'est toi qui as joué le dernier morceau. " + ("Tout le monde s'en souviendra. +40 réputation, +3000 fans" if good else "+15 réputation")]
		"sunrise":
			Game.reputation += 20 if good else 8
			cr.fans += 1500 if good else 400
			return ["Le soleil s'est levé pendant ton dernier morceau. " + ("Des milliers de bras levés vers le ciel orange : ce moment tourne partout. +20 réputation" if good else "+8 réputation")]
		"homecoming":
			Game.reputation += 10
			cr.fatigue = 0.0
			cr.fans += 600
			return ["Ta mère a pleuré pendant le drop. Tu repars le cœur plein : fatigue remise à 0, +10 réputation, +600 fans."]
		"idol":
			Game.reputation += 35 if good else 12
			cr.fans += 2500 if good else 600
			return ["Après le set, ton idole te serre dans ses bras : « Tu vas me remplacer, toi. » " + ("+35 réputation, +2500 fans" if good else "+12 réputation")]
	return []


## Affiche du festival : line-up par etages, ta place depend de ton classement
static func lineup(v: Dictionary, secret := false) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(v.id) + int((c().day - 1) / YEAR)
	var others: Array = top100().filter(func(x): return not x.me)
	var tiers := [[], [], [], []]
	var counts := [2, 5, 8, 12]
	var start := [0, 4, 15, 40]
	for k in 4:
		for j in counts[k]:
			var idx: int = start[k] + rng.randi_range(0, 10) + j
			if idx < others.size():
				var nm: String = others[idx].name
				if not nm in tiers[0] + tiers[1] + tiers[2] + tiers[3]:
					tiers[k].append(nm)
	var r := world_rank()
	var my_tier := 0 if r <= 5 else (1 if r <= 20 else (2 if r <= 60 else 3))
	var me: String = "INVITÉ SURPRISE" if secret else Game.dj_name.to_upper()
	tiers[my_tier].insert(rng.randi_range(0, tiers[my_tier].size()), "*" + me)
	return tiers
