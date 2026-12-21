## The camper as the animal-control catcher (CHANGE-BRIEF.md, "Revised 19 Dec 2026: the camper comes as the catcher,
## with a net"; the author's look, "A: khaki uniform"): his red shirt and jeans made a khaki uniform shirt (pockets,
## buttons, a badge, a paw patch on each arm) and olive trousers, and a blue baseball cap with a white paw where his
## beanie was, skinned to his head bone so it moves with him. All of it is made in Blender by
## `tools/blender/build_catcher_wear.py`; nothing here builds a mesh or a clip. `officer.gd` `_dress()` calls `dress()`
## once.
extends RefCounted

## His uniform: the camper's own texture (TiZeta's cicciotto.png), recoloured.
const CLOTHES := preload("res://assets/characters/chubby_boy_catcher.png")
## His cap ("Cap"), on the camper's own skeleton, bone for bone, with no clips.
const WEAR := preload("res://assets/characters/catcher_wear.glb")
## The body's material in the camper's rig, whose texture is swapped, as the cook's is (cook_wear.gd).
const BODY := "ChubbyBoy"


## Dress the camper's rig in `model` as the catcher: his uniform, his cap, and his beanie (the raccoon's now) hidden.
static func dress(model: Node) -> void:
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var sk: Skeleton3D = skeletons[0]
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if "Beanie" in String(mi.name):
			mi.visible = false
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat and mat.resource_name == BODY:
				var copy := mat.duplicate() as BaseMaterial3D
				copy.albedo_texture = CLOTHES
				mi.set_surface_override_material(s, copy)
	# The wear's meshes sit under a copy of his skeleton; each moves across to his, as it was there, and its skin binds
	# to his bones by name.
	var wear := WEAR.instantiate()
	for mi: MeshInstance3D in wear.find_children("*", "MeshInstance3D", true, false):
		var at := mi.transform
		mi.owner = null
		mi.get_parent().remove_child(mi)
		sk.add_child(mi)
		mi.transform = at
		mi.skeleton = NodePath("..")
	wear.free()


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the beanie given back at his tree"): his beanie back on his head, his cap gone:
## the camper again, as in Level 1.
static func beanie_back(model: Node) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if "Beanie" in String(mi.name):
			mi.visible = true
		elif "Cap" in String(mi.name):
			mi.visible = false
