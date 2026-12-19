extends Node3D
## The town's tree crowns, see-through (CHANGE-BRIEF.md, 18 Dec 2026, "the town's tree crowns see-through"): the pocket
## park's oak and maple, and the row of trees south of it, built by town.gd (`crowns`).
## Each crown is drawn on its own, half see-through (`SEE_THROUGH`), and fades further (`BEHIND`) while he's behind it
## or in it as the camera sees him, so a crown never hides him. Drawn only: no collider and no shadow, so the walkways,
## climbing and everyone's sight are as they were.
## Presentation: it reads where he and the camera are, and writes nothing but its own crowns' see-through-ness.

const LowPoly := preload("res://scripts/lowpoly.gd")

## How see-through a crown is, as its alpha: in the open, and while he's behind it or in it.
const SEE_THROUGH := 0.55
const BEHIND := 0.15
## How long a crown takes to fade from the one to the other.
const FADE_TIME := 0.25
## His middle, over his feet, and how far round it counts (about his own half length): a crown is behind him when the
## line from the camera to his middle passes within BODY of its shape.
const MIDDLE := 0.35
const BODY := 0.3

## Each crown: "center", "radius" (each way), "mesh" (its MeshInstance3D), "mat" (its own material), "alpha" (now).
var crowns: Array[Dictionary] = []
var _player: Node3D


## Adds a crown: a low-poly ball round `center`, `radius` each way, painted `color`, its corners jittered by up to
## `jitter` from `seed`, as LowPoly.add_icosphere has it.
func add(center: Vector3, radius: Vector3, jitter: float, seed: int, color: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_icosphere(st, center, radius, 1, jitter, seed, func(_n: Vector3) -> Color: return color)
	var mesh := st.commit()
	var mat := LowPoly.material().duplicate() as StandardMaterial3D
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 1.0, 1.0, SEE_THROUGH)
	mesh.surface_set_material(0, mat)
	var inst := MeshInstance3D.new()
	inst.name = "Crown%d" % crowns.size()
	inst.mesh = mesh
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)
	crowns.append({"center": center, "radius": radius, "mesh": inst, "mat": mat, "alpha": SEE_THROUGH})


func _process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var camera := get_viewport().get_camera_3d()
	var step := delta * (SEE_THROUGH - BEHIND) / FADE_TIME
	for crown: Dictionary in crowns:
		var want := SEE_THROUGH
		if _player != null and camera != null \
				and hides(crown, camera.global_position, _player.global_position + Vector3.UP * MIDDLE):
			want = BEHIND
		crown.alpha = move_toward(crown.alpha, want, step)
		var mat: StandardMaterial3D = crown.mat
		var c := mat.albedo_color
		c.a = crown.alpha
		mat.albedo_color = c


## Whether `crown` stands between the camera at `eye` and `point`, or holds `point`: the line from the one to the other
## passes through its shape, grown by BODY each way.
static func hides(crown: Dictionary, eye: Vector3, point: Vector3) -> bool:
	var r: Vector3 = crown.radius + Vector3.ONE * BODY
	var a: Vector3 = (eye - crown.center) / r
	var b: Vector3 = (point - crown.center) / r
	var ab := b - a
	var t := clampf(-a.dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
	return (a + ab * t).length() < 1.0
