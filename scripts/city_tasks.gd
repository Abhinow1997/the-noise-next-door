extends "res://scripts/camp_tasks.gd"
## Level 2's to-do list: the city's nine tasks (CHANGE-BRIEF.md, revised 16 Dec 2026: "Level 2, the city", its tasks;
## the canvas's "The tasks, by number"), kept as camp_tasks.gd keeps the camp's, so the TO DO page (plan_note.gd) shows
## them as it shows Level 1's. Built since 17 Dec 2026 with the arrival (city_arrival.gd; CHANGE-BRIEF.md, "what phase 2
## of the city builds, the arrival").
##
## The first, Cross the road like a chicken, is the key task: from where Level 2 opens it's at the bottom of the screen,
## and the list shows it alone. It's ticked on the kerb strip, as he arrives (city_arrival.gd), and then the town's six
## are revealed (`reveal`). Their names are 4 to 7 words and their hints 5 at most, the canvas's. Each is ticked by its
## own place, built in its phase (3 and 4); till then they're on the list, not done.
## The finale's two (`FINALE`), Send the dogs up the wrong tree and Slip past the dogcatcher's van, aren't on the list:
## as the canvas's Tasks page has them, "they come up as key tasks at the bottom of the screen as the finale reaches
## them, as the cake's did. They're not on the page." Its phases (5 and 6) put each on with `add_finale()`
## (camp_tasks.gd), which marks it a key task and `finale`; the page never shows one (`shown`).


func _init() -> void:
	list = [
		{"id": "road", "text": "Cross the road like a chicken", "done": false, "key": true,
			"hint": "Time the gaps, or tunnel."},
		{"id": "dumpster", "text": "Order off the dumpster's secret menu", "done": false, "town": true,
			"hint": "Hop in while it's open."},
		{"id": "pie", "text": "Pinch the pie while they scroll", "done": false, "town": true,
			"hint": "Wait for the phone ding."},
		{"id": "donut", "text": "Swipe the cook's coffee-break donut", "done": false, "town": true,
			"hint": "Make a racket elsewhere."},
		{"id": "bin", "text": "Prove the raccoon-proof bin wrong", "done": false, "town": true,
			"hint": "Three cords. Stay dark."},
		{"id": "birdbath", "text": "Wash dinner in the birdbath, obviously", "done": false, "town": true,
			"hint": "Bring food. Mind the dog."},
		{"id": "dominoes", "text": "Topple the bins like dominoes", "done": false, "town": true,
			"hint": "Shove the first one."},
	]


## The finale's two, put on the list as the finale reaches each (`add_finale()`), at the bottom of the screen, never on
## the page.
const FINALE: Array[Dictionary] = [
	{"id": "dogs", "text": "Send the dogs up the wrong tree", "hint": "Circle a tree, then vanish."},
	{"id": "van", "text": "Slip past the dogcatcher's van", "hint": "Under it, not past it."},
]


## The tasks the page shows: the road alone till he's arrived, then it and the town's six (as camp_tasks.gd shows the
## first alone till the tutorial reveals the camp's). Never the finale's two.
func shown() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for task: Dictionary in list:
		if task.get("finale", false):
			continue
		if revealed or not task.get("town", false):
			out.append(task)
	return out


## How many of the town's six are done.
func town_done() -> int:
	return list.filter(func(t: Dictionary) -> bool: return t.get("town", false) and t.done).size()
