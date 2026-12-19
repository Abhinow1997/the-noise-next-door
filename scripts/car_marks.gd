extends Control
## The highway's warning marks (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, its second piece,
## the warnings"; Level 2's revision "Level 2, the city, from where the roll leaves him", "The numbers", "Its warnings": "a
## mark at the screen's edge 1.5 s before a car's in view"). The traffic shows on screen for only about 0.6 s before it
## reaches him, so each car coming shows a mark WARN before it comes into view, at the edge of the screen where it'll come
## in: a pair of headlights with a chalk arrow ahead of them, pointing the way it's coming. It starts faint and small and
## grows to full as the car comes in, then it's gone: the car's in view.
##
## "In view" is with the camera where it is now: some corner of the car's box inside the camera's frustum, and the car out
## of its bore (`entry`). Its time till then is how far its front has to go to get there, over its speed. So as the camera
## follows him, a mark's time moves with it. Near a portal a car can be in view less than WARN after it comes out of its
## bore's dark, so the cars still to come are marked too, where the lane's timetable has them (highway.gd `next_out`,
## `z_at`): the mark's up WARN before, whether or not the car's on the road yet.
##
## Presentation: it reads the highway's cars (highway.gd `traffic`) and the camera, and writes nothing but its own drawing.
## Built by main.gd `_ready_city()`, on a layer under the level's own UI.

const TitleMenu := preload("res://scripts/title_menu.gd")
const Spotlight := preload("res://scripts/spotlight.gd")
const City := preload("res://scripts/city.gd")
const RoadCar := preload("res://scripts/road_car.gd")
const Highway := preload("res://scripts/highway.gd")

## How long before a car's in view its mark shows (s): the brief's.
const WARN := 1.5
## Where a mark sits and how big it is (pixels at 720 high): how far in from the screen's edge its headlights are, how far
## apart they are (a truck's TRUCK_WIDE as far), their size and their glow's, how far ahead of them the arrow's tip is,
## the arrow's size, and its chalk line and the dark rim round it.
const INSET := 30.0
const LIGHTS_APART := 11.0
const TRUCK_WIDE := 1.35
const LIGHT := 5.0
const GLOW := 11.0
const TIP := 34.0
const ARROW := 13.0
const LINE := 5.0
const RIM := 3.5
## As it shows, WARN before the car's in view, it's this faint and this small; it grows to full as the car comes in.
const FAINT := 0.3
const SMALL := 0.65
## The headlights' colour, the cars' own (road_car.gd HEAD).
const HEAD := RoadCar.HEAD

## Set before it's added: the camera, and the highway whose cars it marks.
var camera: Camera3D
var highway: Highway
## The marks up now, worked out each frame, for its drawing and for the tests: for each, its car's lane and the tick it
## comes out of its bore (which name the car, on the road or still to come), its time till it's in view (s), where the
## mark is on the screen (px), the way the car's coming there, on the screen (a unit vector), and whether it's a truck.
var marks: Array[Dictionary] = []

var _arrows: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The arrows are chalk, as the hints' writing is; the headlights are drawn under them, clean.
	_arrows = Control.new()
	_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arrows.material = TitleMenu.chalk()
	_arrows.draw.connect(_draw_arrows)
	add_child(_arrows)


func _process(_delta: float) -> void:
	marks.clear()
	if camera and highway:
		var planes := camera.get_frustum()
		var screen := get_viewport_rect().size
		var inset := INSET * screen.y / 720.0
		for car: RoadCar in highway.traffic:
			if is_instance_valid(car) and not car.is_queued_for_deletion():
				_mark(planes, screen, inset, car.get_meta("lane"), car.get_meta("out"), car.front().z)
		# The cars still to come, one a lane.
		for lane in Highway.LANE_X.size():
			var out := highway.next_out(lane)
			if out >= 0:
				var front: float = Highway.z_at(lane, out, highway.tick) + Highway.WAYS[lane] * Highway.length_of(lane) * 0.5
				_mark(planes, screen, inset, lane, out, front)
	queue_redraw()
	_arrows.queue_redraw()


## Marks the car of `lane` out of its bore on tick `out`, its front at `front_z` now, if it's WARN or less from in view.
func _mark(planes: Array[Plane], screen: Vector2, inset: float, lane: int, out: int, front_z: float) -> void:
	var e := entry(planes, lane, front_z)
	if e.is_empty() or e.t <= 0.0 or e.t > WARN:
		return
	var at := camera.unproject_position(e.at)
	var on := camera.unproject_position(e.at + Vector3(0.0, 0.0, Highway.WAYS[lane]))
	marks.append({
		"lane": lane,
		"out": out,
		"t": e.t,
		"at": at.clamp(Vector2(inset, inset), screen - Vector2(inset, inset)),
		"way": (on - at).normalized(),
		"truck": Highway.TRUCKS[lane],
	})


## When the car of `lane`, its front at `front_z` now, comes into view of the camera whose frustum is `planes`, with the
## camera where it is now: {t, at}, its time till then (s, 0 or less if it's in view or past) and the point on its lane's
## middle, on the road, where it comes in; empty if it never does (its lane's off the screen, or the part of it on the
## screen is in a bore). In view is some corner of its box (its width, its height, from its front) inside the frustum, and
## its front out of its bore.
static func entry(planes: Array[Plane], lane: int, front_z: float) -> Dictionary:
	var x: float = Highway.LANE_X[lane]
	var width := Highway.width_of(lane)
	var height := RoadCar.TRUCK.z if Highway.TRUCKS[lane] else RoadCar.CABIN_TOP
	var speed: float = Highway.SPEEDS[lane]
	var lo := INF
	var hi := -INF
	for side: float in [-0.5, 0.5]:
		for y: float in [0.0, height]:
			var span := _span(planes, x + side * width, y)
			if span.x <= span.y:
				lo = minf(lo, span.x)
				hi = maxf(hi, span.y)
	if lo > hi:
		return {}
	if Highway.WAYS[lane] > 0:
		# Southbound, coming down the screen out of the north bore.
		var down := maxf(lo, City.NORTH)
		if down > hi:
			return {}
		return {"t": (down - front_z) / speed, "at": Vector3(x, 0.0, down)}
	var up := minf(hi, City.SOUTH)
	if up < lo:
		return {}
	return {"t": (front_z - up) / speed, "at": Vector3(x, 0.0, up)}


## Of the line along the road (z) at `x`, `y`, the part inside the frustum's `planes`: (from, till) in z, or from more than
## till if none of it is. A point's inside when it's on no plane's outer side (Camera3D `is_position_in_frustum`).
static func _span(planes: Array[Plane], x: float, y: float) -> Vector2:
	var lo := -INF
	var hi := INF
	for plane: Plane in planes:
		var room := plane.d - plane.normal.x * x - plane.normal.y * y
		if absf(plane.normal.z) < 1e-6:
			if room < 0.0:
				return Vector2(1.0, -1.0)
		elif plane.normal.z > 0.0:
			hi = minf(hi, room / plane.normal.z)
		else:
			lo = maxf(lo, room / plane.normal.z)
	return Vector2(lo, hi)


## How far a mark's grown, from 0 as it shows to 1 as its car comes in.
static func grown(t: float) -> float:
	return clampf(1.0 - t / WARN, 0.0, 1.0)


func _draw() -> void:
	var px := size.y / 720.0
	for mark: Dictionary in marks:
		var k := grown(mark.t)
		var alpha := lerpf(FAINT, 1.0, k)
		var big := lerpf(SMALL, 1.0, k) * px
		var way: Vector2 = mark.way
		var across := Vector2(-way.y, way.x)
		var apart := LIGHTS_APART * (TRUCK_WIDE if mark.truck else 1.0)
		for side: float in [-1.0, 1.0]:
			var light: Vector2 = mark.at + across * side * apart * big
			draw_circle(light, GLOW * big, Color(HEAD, 0.22 * alpha))
			draw_circle(light, LIGHT * big, Color(HEAD, alpha))


func _draw_arrows() -> void:
	var px := size.y / 720.0
	for mark: Dictionary in marks:
		var k := grown(mark.t)
		var alpha := lerpf(FAINT, 1.0, k)
		var big := lerpf(SMALL, 1.0, k) * px
		var way: Vector2 = mark.way
		var across := Vector2(-way.y, way.x)
		var tip: Vector2 = mark.at + way * TIP * big
		var arms := PackedVector2Array([tip - (way - across) * ARROW * big, tip, tip - (way + across) * ARROW * big])
		_arrows.draw_polyline(arms, Color(Spotlight.TINT, 0.9 * alpha), (LINE + RIM * 2.0) * big, true)
		_arrows.draw_polyline(arms, Color(TitleMenu.CHALK, alpha), LINE * big, true)
