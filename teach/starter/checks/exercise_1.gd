extends "res://checks/check_base.gd"
## Exercise 1, the source: a noise puts the chance back where it came from (occupancy_map.gd hear()).
## - The map believes the target is in one cell, and a noise comes from another, which the map had crossed off:
##   HEARD of the chance goes on the noise's cell and the cells round it, and the rest shrinks to make room, so
##   it all still adds up to 1.
## - The same with all of the chance off the map, as before anything's been heard.
## Run it from this project's folder:
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

## Where the map believes the target is, cell (6, 14), and where the noise comes from, cell (27, 19).
const WAS_AT := Vector2(3.25, 7.25)
const NOISE_AT := Vector2(13.75, 9.75)


func run() -> void:
	level.auto_update = false
	var map := new_map()
	var noise_cell := map.cell_at(NOISE_AT)
	var noise_name := cell_name(noise_cell)
	var was_name := cell_name(map.cell_at(WAS_AT))
	# The map believes the target is at WAS_AT: all of the chance there, and none on the noise's cell.
	map.place(WAS_AT)
	map.hear(NOISE_AT)
	var on_noise := map.chance_within(NOISE_AT, Map.LEAD_DISC / 2.0)
	var why := ""
	if on_noise < Map.HEARD - TOLERANCE or map.chance[noise_cell] <= 0.0:
		why = ("The noise came from cell %s, but after hear() the chance on it and the cells round it adds up to %s,"
			+ " not HEARD (0.8).\nThe map had crossed cell %s off: it held 0 before the noise. hear() should add"
			+ " HEARD of the chance onto\nthe cells disc() gives for where the noise came from, shared between them,"
			+ " whatever they held before:\nadded, not multiplied, since anything times 0 is still 0.") % [
			noise_name, amount(on_noise), noise_name]
		var likeliest := _likeliest(map)
		if likeliest >= 0 and map.centre(likeliest).distance_to(NOISE_AT) > Map.LEAD_DISC / 2.0 + 0.001:
			why += "\nThe map still has most of it, %s, on cell %s." % [amount(map.chance[likeliest]),
				cell_name(likeliest)]
			if cell_name(likeliest) == was_name:
				why += " That's where it believed the target was before the noise."
	elif on_noise > Map.HEARD + TOLERANCE:
		why = ("The noise came from cell %s, and after hear() the chance on it and the cells round it adds up to %s,"
			+ " not HEARD (0.8).\nA noise doesn't make the guards sure: the rest, 0.2 of it, stays where the map"
			+ " had it (cell %s), shrunk to make room.") % [noise_name, amount(on_noise), was_name]
	if not expect(why.is_empty(), "a noise from cell %s, which the map had crossed off, puts HEARD (0.8) of the"
			% noise_name + " chance on it and the cells round it", why):
		return
	var total := map.total()
	if not expect(absf(total - 1.0) < TOLERANCE, "the rest shrinks to make room: it all still adds up to 1",
			("After hear(), the chance adds up to %s, not 1 (every cell's chance and the off-the-map share, `off`).\n"
			+ "Before adding the noise's share, shrink everything to make room: multiply every cell's chance, and"
			+ " `off`,\nby 1 - HEARD (0.2).") % amount(total)):
		return
	# Nothing on the grid at all: all of the chance off the map, as before anything's been heard.
	map.forget()
	map.hear(NOISE_AT)
	on_noise = map.chance_within(NOISE_AT, Map.LEAD_DISC / 2.0)
	total = map.total()
	expect(absf(on_noise - Map.HEARD) < TOLERANCE and absf(map.off - (1.0 - Map.HEARD)) < TOLERANCE
			and absf(total - 1.0) < TOLERANCE,
			"with all of the chance off the map, a noise still puts HEARD on its cells, and 0.2 stays off the map",
			("All of the chance was off the map (forget(), as before anything's been heard). After a noise from"
			+ " cell %s, the chance\non it and the cells round it adds up to %s (it should be 0.8), the off-the-map"
			+ " share `off` is %s (0.2),\nand it all adds up to %s (1). Shrink `off` with the cells to make room,"
			+ " then add the noise's share.") % [noise_name, amount(on_noise), amount(map.off), amount(total)])


## The cell with the most chance, or -1 if none holds any; a tie goes to the lower cell number.
func _likeliest(map: Map) -> int:
	var best := -1
	for i in map.chance.size():
		if map.chance[i] > 0.0 and (best < 0 or map.chance[i] > map.chance[best]):
			best = i
	return best
