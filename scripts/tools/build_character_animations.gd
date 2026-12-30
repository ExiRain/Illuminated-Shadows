extends SceneTree

const CHARACTERS: Dictionary[String, String] = {
	"res://assets/art/characters/vaelor/vaelor": "res://data/player/vaelor_hitboxes.tres",
	"res://assets/art/characters/villagers/farmer": "res://data/enemies/farmer_hitboxes.tres",
}
const SPRITE: String = "Sprite2D"
const HITBOX: String = "Hitbox/CollisionShape2D"
const FACE: String = "Face"

var frames: Array
var pivot: Vector2
var hitboxes: Array[Rect2]
var faces: Array[Rect2]


func _initialize() -> void:
	var failed: bool = false
	for sheet: String in CHARACTERS:
		var target: String = sheet + "_animations.tres"
		var library: AnimationLibrary = _build_library(sheet + ".json", CHARACTERS[sheet])
		var error: Error = _save_library(library, target) if library else ERR_INVALID_DATA
		failed = failed or error != OK
		print("%s: %s" % [target, error_string(error)])
	quit(1 if failed else 0)


func _save_library(library: AnimationLibrary, target: String) -> Error:
	var uid: int = ResourceLoader.get_resource_uid(target)
	var error: Error = ResourceSaver.save(library, target)
	if error == OK and uid != ResourceUID.INVALID_ID:
		error = ResourceSaver.set_uid(target, uid)
	return error


func _build_library(path: String, overrides_path: String) -> AnimationLibrary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var overrides: HitboxOverrides = load(overrides_path)
	if data == null or overrides == null:
		return null
	var meta: Dictionary = data["meta"]
	frames = data["frames"]
	pivot = Vector2(meta["pivot"]["x"], meta["pivot"]["y"])
	hitboxes = _read_slices(meta, "hitbox")
	faces = _read_slices(meta, "face")
	for frame_name: String in overrides.boxes:
		var index: int = frames.find_custom(func(frame: Dictionary) -> bool: return frame["filename"] == frame_name)
		if index == -1:
			push_error("%s: no frame %s in %s" % [overrides_path, frame_name, path])
			return null
		hitboxes[index] = overrides.boxes[frame_name]
	var library: AnimationLibrary = AnimationLibrary.new()
	var reset: Animation = _build_animation("RESET", [0], false)
	_insert_key(reset, HITBOX + ":position", 0.0, Vector2.ZERO)
	_insert_key(reset, HITBOX + ":shape:size", 0.0, RectangleShape2D.new().size)
	library.add_animation(&"RESET", reset)
	for tag: Dictionary in meta["frameTags"]:
		var order: Array[int] = []
		order.assign(range(int(tag["from"]), int(tag["to"]) + 1))
		if tag["direction"] == "pingpong":
			order.append_array(range(int(tag["to"]) - 1, int(tag["from"]), -1))
		library.add_animation(tag["name"], _build_animation(tag["name"], order, tag["repeat"] == 0))
	return library if library.get_animation_list().size() == meta["frameTags"].size() + 1 else null


func _read_slices(meta: Dictionary, slice_name: String) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	rects.resize(frames.size())
	for slice: Dictionary in meta["slices"]:
		if slice["name"] != slice_name:
			continue
		for key: Dictionary in slice["keys"]:
			var bounds: Dictionary = key["bounds"]
			var rect: Rect2 = Rect2()
			if bounds["w"] > 0:
				rect = Rect2(bounds["x"], bounds["y"], bounds["w"], bounds["h"])
				rect.position -= pivot
			for index: int in range(int(key["frame"]), frames.size()):
				rects[index] = rect
	return rects


func _build_animation(animation_name: String, order: Array[int], loops: bool) -> Animation:
	var animation: Animation = Animation.new()
	animation.resource_scene_unique_id = animation_name.replace("-", "_")
	animation.loop_mode = Animation.LOOP_LINEAR if loops else Animation.LOOP_NONE
	_insert_key(animation, SPRITE + ":offset", 0.0, -pivot)
	_insert_key(animation, HITBOX + ":disabled", 0.0, true)
	var milliseconds: int = 0
	var hitbox: Rect2 = Rect2()
	for index: int in order:
		var time: float = milliseconds / 1000.0
		var region: Dictionary = frames[index]["frame"]
		_insert_key(animation, SPRITE + ":region_rect", time, Rect2(region["x"], region["y"], region["w"], region["h"]))
		if hitboxes[index] != hitbox:
			hitbox = hitboxes[index]
			_insert_key(animation, HITBOX + ":disabled", time, not hitbox.has_area())
			if hitbox.has_area():
				_insert_key(animation, HITBOX + ":position", time, hitbox.get_center())
				_insert_key(animation, HITBOX + ":shape:size", time, hitbox.size)
		if faces[index].has_area():
			_insert_key(animation, FACE + ":position", time, faces[index].position)
		milliseconds += int(frames[index]["duration"])
	animation.length = milliseconds / 1000.0
	return animation


func _insert_key(animation: Animation, path: String, time: float, value: Variant) -> void:
	var track: int = animation.find_track(path, Animation.TYPE_VALUE)
	if track == -1:
		track = animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track, path)
		animation.value_track_set_update_mode(track, Animation.UPDATE_DISCRETE)
	animation.track_insert_key(track, time, value)
