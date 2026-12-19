## The diner's cook's look (CHANGE-BRIEF.md, "Revised 17 Dec 2026: the cook's look"): the low-poly man's sweater and
## jeans made a cook's white jacket and check trousers, and a navy waist apron with its towel and a folded paper cap,
## each skinned to his own bones so they move with him. All of it is made in Blender by
## `tools/blender/build_cook_wear.py`; nothing here builds a mesh or a clip. `cook.gd` `_dress()` calls `dress()` once.
extends RefCounted

## His whites and check trousers: the low-poly man's own texture (TiZeta's OMO1), recoloured.
const CLOTHES := preload("res://assets/characters/lowpoly_man_cook.png")
## His apron, its waistband, bow and towel ("Apron"), and his paper cap ("PaperHat"), on the low-poly man's own
## skeleton, bone for bone, with no clips.
const WEAR := preload("res://assets/characters/cook_wear.glb")
## The body's material in the low-poly man's rig, whose texture is swapped, as `campsite.gd` swaps the keeper's.
const BODY := "LowpolyMan"


## Dress the low-poly man's rig in `model` as the cook.
static func dress(model: Node) -> void:
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var sk: Skeleton3D = skeletons[0]
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat and mat.resource_name == BODY:
				var copy := mat.duplicate() as BaseMaterial3D
				copy.albedo_texture = CLOTHES
				mi.set_surface_override_material(s, copy)
	# The wear's meshes sit under a copy of his skeleton; each moves across to his, as it was there, and its skin
	# binds to his bones by name.
	var wear := WEAR.instantiate()
	for mi: MeshInstance3D in wear.find_children("*", "MeshInstance3D", true, false):
		var at := mi.transform
		mi.owner = null
		mi.get_parent().remove_child(mi)
		sk.add_child(mi)
		mi.transform = at
		mi.skeleton = NodePath("..")
	wear.free()
