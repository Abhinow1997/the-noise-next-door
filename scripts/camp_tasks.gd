extends RefCounted
## Level 1's to-do list: the campsite's tasks (GDD 7.4), which took the place of the
## prototype's (the bin, the lid, the cans, the gnome and the nap) on 23 Oct 2026, when
## the author chose "Replace with camp tasks" and the first three to build: Steal the
## marshmallows, Music off and Raid the cooler. The puzzles at the camp (campsite.gd)
## tick them off with `done(id)`; main.gd laughs, and THE PLAN (plan_note.gd) shows the
## list. No ending yet: when all of them are done, nothing more happens (the author: "No
## ending yet").
## On 24 Oct 2026, with THE PLAN, the list got a first task: following the party's music
## to the camp, which main.gd ticks off when he gets there. It's a key task, the one to
## follow now: THE PLAN keeps it at the bottom of the screen until it's done (the author:
## "if there is a specific task like investigate the music at the start when it come
## down let it linger down at the bottom").
## On 26 Oct 2026 the camp's tasks became the sub-tasks of one main task, Rock the party,
## which the list shows only once the tutorial at the camp has revealed it (main.gd,
## camp_tutorial.gd). The author: "before this there should be no taks other than
## "identify the music" and the in the rock the party main task should have sub tasks
## like steal marshmellows and all others which we have". The name is Claude Code's
## reading of that. Rock the party is done when all of its sub-tasks are.
## Since 8 Nov 2026 the TO DO page has shown no main task, just the tasks (plan_note.gd). On 22
## Nov 2026 Rock the party came out of the code as well (the author: "Rock the party remove this
## it should be just tasks", then "Remove it from code"; CHANGE-BRIEF.md's revision of that day):
## the camp's tasks are a plain list, each marked `camp`, which the tutorial reveals together
## (`revealed`). There's no main task to tick: all_done() says when every task is done.
## Since 23 Nov 2026 there's an ending (camp_finale.gd): once five of the camp's tasks are done, the
## camper's cake, his laces, his beanie and the chase out of the camp, each with a key task added to the
## list as it comes up (`add_finale`). all_done() doesn't count those. Since 9 Dec 2026 it's once all of the camp's
## tasks are done (`camp_count`), and its one task, the cake's, is then all the list shows (`shown`).

## On 7 Nov 2026 each task got a hint, how it's done, which the TO DO list writes under
## itself while the mouse is on that task (plan_note.gd). Claude Code's words.
## On 27 Nov 2026 the tasks' names grew to 4 to 7 words, saying a little of where or whom (the author: "the
## task in the to-do list need to be a little longer ... they don't need to be like complete sentences, but like 4
## to 5 words, like maybe 6 to 7 words"; the names are Claude Code's). Their hints stay at 5 words at most. Before,
## they were: Investigate the music, Steal the marshmallows, Turn the music off, Raid the cooler, Dismantle the
## tent, Raid the bear bag, Eat the pizza and Scare a camper.
## On 30 Nov 2026 they were made funny, still 4 to 7 words (the author: "make the names of tasks funny", then "Use these
## names"; the names are Claude Code's), their hints as they were. Till then: Follow the music through the woods, Steal
## the marshmallows from the backpack, Shut off the party's music, Raid the cooler on the picnic table, Bring one of the
## tents down, Raid the bear bag in the tree, Trip a camper with the crate's rope, Eat the pizza off the party table, Give
## a camper a nasty scare and Lose the camper's hammer in the stream. The cake's three (camp_finale.gd) came off the list
## the same day: "no need to specifically mention" them.

## A task has just been ticked off.
signal ticked(id: String)
## Since 29 Nov 2026: a task that was done is back on the list, not done (`undo`; the tent, pitched again).
signal reopened(id: String)

var list: Array[Dictionary] = [
	{"id": "investigate", "text": "Sniff out the racket next door", "done": false, "key": true,
		"hint": "Follow the music's waves."},
	# Since 9 Dec 2026 the camp's eight are in the author's order ("just reorder the sequence of the tasks"): the
	# marshmallows, the music, the pizza, the cooler, the hammer, the tent, the bear bag and the box; since 15 Dec 2026
	# the rope in the bear bag's place. Till 9 Dec: the marshmallows, the music, the cooler, the tent, the bear bag, the
	# pizza, the box and the hammer.
	{"id": "marshmallows", "text": "Free the marshmallows from backpack jail", "done": false, "camp": true,
		"hint": "Unzip the backpack, take it."},
	# Since 30 Nov 2026 he shoves the speaker off its stump (camp_puzzles.gd); its hint was "Pull the plug, get away.".
	{"id": "music", "text": "Cancel the party's terrible playlist", "done": false, "camp": true,
		"hint": "Shove it off its stump."},
	# Added on 23 Nov 2026 (camp_pizza.gd): pull the table's cloth, the boxes drop, eat a slice. Since 8 Dec 2026 its
	# name says pizza (the author: "update the task name for pizza should be there"); "Snatch a slice, act natural" from
	# 30 Nov 2026.
	{"id": "pizza", "text": "Snatch a pizza slice, act natural", "done": false, "camp": true,
		"hint": "Pull the cloth, then eat."},
	{"id": "cooler", "text": "Go ice fishing in the cooler", "done": false, "camp": true,
		"hint": "Jump up, dig for fish."},
	# Added on 27 Nov 2026 (camp_mallet.gd): the mallet the camper puts down by his peg, dropped in the stream (the
	# author: "steal the hammer, and put it into the the water. So it basically floats away"). Its name and hint are
	# Claude Code's.
	{"id": "mallet", "text": "Send the hammer for a swim", "done": false, "camp": true,
		"hint": "Steal it, drop it in."},
	# Added on 8 Nov 2026 (camp_tent.gd). No hint: the author, "don't give any additional
	# details on it".
	# Since 29 Nov 2026 either tent will do (the author: "for tent task it should be any of the two tents u have built"):
	# it was "Bring the camper's tent down".
	{"id": "tent", "text": "Turn a tent into a pancake", "done": false, "camp": true, "hint": ""},
	# Since 15 Dec 2026 the crate's rope's own task again, in the bear bag's place (CHANGE-BRIEF.md's revision of that
	# day, "the bear bag on her head is the finale, and a cutscene into the run"; the author: "keep it and make it the
	# replacement for the crown her head task of just trip someone"): the first fall over it, anyone's, ticks it
	# (camp_trip.gd `_tripped`). Its name and hint are as they were from 27 Nov 2026, when it took the place of Let the
	# balloons go (21 Nov 2026, camp_balloons.gd, id `balloons`), to 8 Dec 2026, when the rope became the cake's (the
	# author then: "intro humans to ground needs to be removed now with cake its two times no ?").
	# Crown her with the bear bag (id `bearbag`, added on 10 Nov 2026, camp_bear_bag.gd; its hint "Drag her chair beneath
	# it.") came off the eight the same day, to be the finale's task (camp_finale.gd): the bag dropped on her head as the
	# camper brings her the cake. Its name was "Make the bear bag rain snacks" from 30 Nov to 9 Dec 2026.
	{"id": "trip", "text": "Introduce a camper to the ground", "done": false, "camp": true,
		"hint": "Tie the rope across paths."},
	# Added on 23 Nov 2026 (camp_box.gd): rustle the keeper's box from inside it, and burst out at
	# whoever comes to look. It replaced Raid the supply tent the same day. Since 8 Dec 2026 it's "A box full of scares"
	# (the author's); it was "Scare a camper off their feet" from 30 Nov 2026.
	{"id": "scare", "text": "A box full of scares", "done": false, "camp": true,
		"hint": "Rustle the box, then pounce."},
]
## Whether the camp's tasks are on the list yet (the tutorial reveals them).
var revealed := false


## The tasks the list shows: the first one, and the camp's once they're revealed. So at a new game it's the first one
## alone, Sniff out the racket next door (the author, 9 Dec 2026: "when the new game starts if the user does a tab to
## look at the tasks / todo listing it should only be "investigate the music""). Since 9 Dec 2026, once the cake's task
## is on the list (camp_finale.gd, `add_finale`), it's that alone (the author: "when that happens make sure only that
## task is listed in the todo listing").
func shown() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var finale := list.filter(func(t: Dictionary) -> bool: return t.get("finale", false))
	if not finale.is_empty():
		out.assign(finale)
		return out
	for task: Dictionary in list:
		if revealed or not task.get("camp", false):
			out.append(task)
	return out


func reveal() -> void:
	revealed = true


## Ticks task `id` off, if it isn't already.
func done(id: String) -> void:
	for task: Dictionary in list:
		if task.id == id and not task.done:
			task.done = true
			ticked.emit(id)


## Since 29 Nov 2026: task `id` back on the list, not done, if it was done (camp_tent.gd: a fallen tent pitched again,
## the author: "if the hammer is not thrown the fat guy builts the fallen tent again ... and also the task becomes
## available again in the todo list no need for a notification for the same"). Quietly: it isn't `ticked`, so there's
## no coin and no scrap; the page just shows it not crossed off (plan_note.gd). Done again, it's ticked as ever.
func undo(id: String) -> void:
	for task: Dictionary in list:
		if task.id == id and task.done:
			task.done = false
			reopened.emit(id)


func is_done(id: String) -> bool:
	for task: Dictionary in list:
		if task.id == id:
			return task.done
	return false


## The first key task not yet done, or an empty one.
func key_task() -> Dictionary:
	for task: Dictionary in list:
		if task.get("key", false) and not task.done:
			return task
	return {}


## Every task done. The cake's (camp_finale.gd, 23 Nov 2026) aren't counted: they come after.
func all_done() -> bool:
	return list.all(func(t: Dictionary) -> bool: return t.done or t.get("finale", false))


## Since 23 Nov 2026 (camp_finale.gd): puts the cake's task `task` on the list, at its end, if it
## isn't there already. Each is a key task, the one to follow now (THE PLAN keeps it at the bottom
## of the screen), marked `finale`.
func add_finale(task: Dictionary) -> void:
	for t: Dictionary in list:
		if t.id == task.id:
			return
	var t := task.duplicate()
	t.merge({"done": false, "key": true, "finale": true}, true)
	list.append(t)


## How many of the camp's tasks are done.
func camp_done() -> int:
	return list.filter(func(t: Dictionary) -> bool: return t.get("camp", false) and t.done).size()


## Since 9 Dec 2026: how many tasks the camp has (eight), every one of them wanted before the cake comes out
## (camp_finale.gd).
func camp_count() -> int:
	return list.filter(func(t: Dictionary) -> bool: return t.get("camp", false)).size()
