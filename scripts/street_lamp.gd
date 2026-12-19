extends Node3D
## Level 2's streetlight at the back lane's mouth, as the moth's home (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase
## 2 of the city builds, the moth at the streetlight"). town.gd puts it under the lamp, where the moth circles from
## (props/moths.gd `fire`, as the campfire in Level 1): lit all night, so burning() is always true and the moth's always
## shown there. Its light itself comes with the town's night, in the look's phase. It decides nothing.
## Written by Claude Code on 17 Dec 2026.


## Whether it's lit: always (the moth asks it, as it asks the campfire).
func burning() -> bool:
	return true
