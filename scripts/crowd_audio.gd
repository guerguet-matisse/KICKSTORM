class_name CrowdAudio
extends Node
## Son de la foule : uniquement une clameur de stade sur les drops.

static var _cache := {}
var shots: Array[AudioStreamPlayer] = []
var size_db := 0.0
var last := -1


static func wav(id: String) -> AudioStreamWAV:
	if not _cache.has(id):
		var w := Synth.to_wav(Synth.sample(id), false)
		w.loop_mode = AudioStreamWAV.LOOP_DISABLED
		_cache[id] = w
	return _cache[id]


func _ready() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new()
		add_child(p)
		shots.append(p)


func drop(power: float) -> void:
	var k := randi() % 3
	if k == last:
		k = (k + 1) % 3
	last = k
	var p := shots[0] if not shots[0].playing else shots[1]
	p.stream = wav("stadium%d" % k)
	p.volume_db = -11.0 + power * 4.0 + size_db
	p.pitch_scale = randf_range(0.97, 1.03)
	p.play()


func update(_delta: float, _energy: float, _playing: bool, _beat: float, _buildup: bool, _wrecking: bool, crowd_size: int) -> void:
	# plus la salle est grande, plus la clameur est forte
	size_db = clampf(log(maxf(crowd_size, 300.0) / 300.0) / log(10.0) * 2.5, 0.0, 6.0)
