# CAPTURE: how Film 1's footage was made

- **Build:** d54d16a, in a detached worktree (../tnnd-film-d54), imported headless once. No camping pack there, as
  in a clean clone. build_id = sha256 of `git ls-tree -r d54d16a` = 91c0bcaf…2569.
- **Scripted takes:** Godot 4.7.2 Movie Maker (`--write-movie x.avi --fixed-fps 30`), windowed, driven by
  capture/drive.gd (keys only, through Input.parse_input_event; every key logged with its tick and frame in
  `<take>-inputs.jsonl`). Video time = process frames / 30 (Movie Maker writes one frame per process frame).
- **4K:** a capture-only override.cfg in the worktree (viewport stretch 3840 x 2160, scale 3.0), not in the game.
- **User data:** each lane's APPDATA set to its own scratch folder (film-home-a, -b, -c), so the player's real save
  and settings were never touched. The run take wrote save.cfg in film-home-b; continue2 is a new process with the
  same folder.
- **Fixes on the way:** Godot drops held keys when its window loses focus, so the driver re-presses them; a minimised
  window isn't drawn (camp's first take froze 3 s; retaken as camp2, no freeze); the pointer over the title chose
  Settings in the first continue take, so continue2 parks the pointer off the menu first (not game input).
- **Encoding:** AVI to H.264 (NVENC, cq 16) + AAC 192k. Takes and hashes in film-takes/final-d54d16a/.
- **Human take:** city-human.mp4, the author's own screen recording on main's working tree (game source as d54d16a),
  1282 x 754, cropped to 1280 x 720 and upscaled 3x to 3840 x 2160, a silent track added (capture/city-human-inputs.md).
- **Seen, not fixed:** in an earlier run take started 1 s later, the men caught him in the lane and the roll never
  came. Reported to the starting session; the game is not this film's to change.
