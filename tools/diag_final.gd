extends SceneTree

var frame := 0
var main: Node

func _initialize() -> void:
	main = load("res://scenes/main/main.tscn").instantiate()
	get_root().add_child(main)

func _process(_delta: float) -> bool:
	frame += 1
	if frame == 60:
		var world: Node = main.get_node("World")
		var amb: AudioStreamPlayer = world.get_node("AmbientPlayer")
		var mus: AudioStreamPlayer = world.get_node("MusicPlayer")
		var mama: Node = world.get_node("MamaDuck")
		print("ambient: stream=%s playing=%s" % [amb.stream != null, amb.playing])
		print("music: stream=%s playing=%s" % [mus.stream != null, mus.playing])
		print("quack stream: ", mama.get_node("QuackAudio").stream != null)
		print("splash stream: ", mama.get_node("SplashAudio").stream != null)
		print("eat stream: ", mama.get_node("EatAudio").stream != null)
		var d: Node = world.get_node_or_null("Duckling0")
		if d:
			print("peep stream: ", d.get_node("PeepAudio").stream != null)
		print("pause menu exists: ", main.get_node_or_null("PauseMenu") != null)
	if frame >= 400:
		print("long run ok")
		return true
	return false
