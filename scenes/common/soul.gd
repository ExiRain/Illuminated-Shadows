class_name Soul
extends Node2D

signal emptied

const COLORS: Array[Color] = [Color("f0ffff"), Color("98eefa"), Color("3ea6e2"), Color("2058aa")]
const FLYING_SHARE: float = 0.28
const STRANDS: int = 3
const GATHER_TIME: float = 0.38
const LOST_TIME: float = 0.38
const TRAIL_STEP: float = 0.03
const TRAIL_LENGTH: int = 9
const TRAIL_TIME: float = 0.09
const LIGHT_PER_GRAIN: float = 0.18

@export var light_texture: Texture2D

var stats: EnemyStats
var body: Sprite2D
var image: Image
var texture: ImageTexture
var drinker: CharacterVisual
var mouth: Vector2
var drained: bool = false
var eaten: float = 0.0
var trail_wait: float = 0.0
var flying_total: int = 0
var swallowed: int = 0
var resting: Array[Grain]
var flying: Array[Grain]
var lost: Array[Grain]
var trail: Array[PackedVector2Array]

@onready var glow: Node2D = $Glow


class Grain:
	var home: Vector2
	var spot: Vector2
	var leaves: float
	var age: float = 0.0
	var flies: bool
	var strand: float
	var drift: float
	var tone: int
	var color: Color


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if not drained:
		_lose_flying()
	drained = false
	for grain: Grain in lost:
		grain.age += delta
	lost = lost.filter(func(grain: Grain) -> bool: return grain.age < LOST_TIME)
	_leave_trail(delta)
	queue_redraw()
	glow.queue_redraw()
	if resting.is_empty() and flying.is_empty():
		remove_from_group(&"souls")
		if lost.is_empty() and trail.all(func(spots: PackedVector2Array) -> bool: return spots.is_empty()):
			emptied.emit()


func _draw() -> void:
	for index: int in trail.size():
		var faded: Color = Color(COLORS[1], 0.55 * _get_trail_strength(index))
		for spot: Vector2 in trail[index]:
			_draw_grain(spot, faded)
	for grain: Grain in flying:
		_draw_grain(grain.spot, grain.color)
	for grain: Grain in lost:
		_draw_grain(grain.spot + Vector2.DOWN * pow(grain.age / 0.09, 2.0), COLORS[3])


func offer(sprite: Sprite2D, enemy_stats: EnemyStats) -> void:
	body = sprite
	stats = enemy_stats
	add_to_group(&"souls")


func drain(visual: CharacterVisual, face: Vector2, delta: float) -> int:
	drinker = visual
	mouth = to_local(face)
	if not texture:
		_break_up()
	drained = true
	eaten += delta
	while resting and resting[-1].leaves <= eaten:
		var grain: Grain = resting.pop_back()
		image.set_pixelv(Vector2i(grain.home - body.offset), Color.TRANSPARENT)
		flying.append(grain)
	texture.update(image)
	var healed: int = _get_healed()
	_fly(delta)
	return _get_healed() - healed


func _break_up() -> void:
	image = body.texture.get_image().get_region(Rect2i(body.region_rect))
	texture = ImageTexture.create_from_image(image)
	body.texture = texture
	body.region_enabled = false
	var bounds: Rect2i = image.get_used_rect()
	for y: int in range(bounds.position.y, bounds.end.y):
		for x: int in range(bounds.position.x, bounds.end.x):
			if image.get_pixel(x, y).a > 0.0:
				var along: float = float(x - bounds.position.x) / bounds.size.x
				resting.append(_make_grain(Vector2(x, y) + body.offset, along if mouth.x < 0.0 else 1.0 - along))
	resting.sort_custom(func(first: Grain, second: Grain) -> bool: return first.leaves > second.leaves)
	set_physics_process(true)


func _make_grain(home: Vector2, along: float) -> Grain:
	var grain: Grain = Grain.new()
	grain.home = home
	grain.leaves = (0.65 * randf() + 0.35 * along) * stats.soul_time
	grain.flies = randf() < FLYING_SHARE
	grain.strand = TAU * (randi() % STRANDS) / STRANDS
	grain.drift = randf_range(-1.0, 1.0)
	grain.tone = mini(randi() % 3, 1)
	flying_total += int(grain.flies)
	return grain


func _get_healed() -> int:
	return roundi(stats.soul_health * swallowed / maxf(flying_total, 1.0))


func _fly(delta: float) -> void:
	var flight_time: float = stats.soul_flight_time + stats.soul_flight_time_per_pixel * absf(mouth.x)
	var still_flying: Array[Grain] = []
	for grain: Grain in flying:
		grain.age += delta
		if grain.age < (flight_time if grain.flies else GATHER_TIME * 0.6):
			_move_grain(grain, grain.age / flight_time)
			still_flying.append(grain)
		elif grain.flies:
			swallowed += 1
			drinker.shine(to_global(mouth), LIGHT_PER_GRAIN)
	flying = still_flying


func _move_grain(grain: Grain, flown: float) -> void:
	var share: float = pow(flown, 1.5)
	var turn: float = 9.0 * share - eaten / 0.17 + grain.strand
	var gathered: float = minf(grain.age / GATHER_TIME, 1.0)
	grain.color = COLORS[grain.tone if cos(turn) > -0.2 else 2]
	if not grain.flies:
		grain.spot = grain.home + Vector2.UP * 3.0 * gathered
		return
	var start: Vector2 = Vector2(0.0, -8.0)
	var rise: Vector2 = Vector2(0.1 * mouth.x, -52.0)
	var approach: Vector2 = Vector2(0.5 * mouth.x, mouth.y - 16.0)
	var side: Vector2 = start.bezier_derivative(rise, approach, mouth, share).normalized().orthogonal()
	var width: float = pow(1.0 - share, 0.7)
	var sway: float = 2.2 * width * sin(turn) + 1.6 * sin(PI * share) * sin(5.0 * share - eaten / 0.42)
	var stream: Vector2 = start.bezier_interpolate(rise, approach, mouth, share)
	stream += side * (sway + grain.drift * (0.3 + 0.5 * width))
	grain.spot = grain.home.lerp(stream, smoothstep(0.0, 1.0, gathered))


func _lose_flying() -> void:
	for grain: Grain in flying:
		grain.age = 0.0
	lost.append_array(flying)
	flying.clear()


func _leave_trail(delta: float) -> void:
	trail_wait -= delta
	if trail_wait > 0.0:
		return
	trail_wait += TRAIL_STEP
	var spots: PackedVector2Array = PackedVector2Array()
	for grain: Grain in flying:
		spots.append(grain.spot)
	trail.push_front(spots)
	trail.resize(mini(trail.size(), TRAIL_LENGTH))


func _get_trail_strength(index: int) -> float:
	return exp(-index * TRAIL_STEP / TRAIL_TIME)


func _draw_grain(spot: Vector2, color: Color) -> void:
	draw_rect(Rect2(floorf(spot.x), minf(floorf(spot.y), -1.0), 1.0, 1.0), color)


func _on_glow_draw() -> void:
	for index: int in trail.size():
		for spot: Vector2 in trail[index]:
			_draw_light(spot, 4.0, 0.06 * _get_trail_strength(index))
	_draw_light(Vector2(0.0, -4.0), 16.0, 0.2 * minf(flying.size() / 40.0, 1.0))
	if drinker:
		_draw_light(mouth, 7.0, 0.45 * drinker.light)


func _draw_light(center: Vector2, radius: float, strength: float) -> void:
	var area: Rect2 = Rect2(center, Vector2.ZERO).grow(radius)
	glow.draw_texture_rect(light_texture, area, false, Color(1.0, 1.0, 1.0, strength))
