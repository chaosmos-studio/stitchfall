extends SceneTree

# Lets players with one lazy habit loose in the rooms, to find the rooms that beat themselves:
#   godot --headless --fixed-fps 60 --path . -s res://tools/robots.gd -- <first room> <last room> [seconds]
# Prints one line a room with the habits that sewed it, and how long each took. With "shaky" as the fourth argument
# it replays each room's proved route with every step a little early or late instead, and prints how many still
# finish without an unravel, which shows how much slack a room gives a thumb.

const SHIFT_EVERY: Array[int] = [20, 35, 50, 75, 110]


func _initialize() -> void:
	_run()


func _run() -> void:
	StitchfallProgress.path = "user://robots_progress.cfg"
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var frames: int = int(float(args[2] if args.size() > 2 else "10") * 60.0)
	if args.has("shaky"):
		await _shake_routes(int(args[0]), int(args[1]))
		quit()
		return
	for room: int in range(int(args[0]), int(args[1]) + 1):
		var won: PackedStringArray = PackedStringArray()
		for habit: String in _habits(frames):
			var played: Dictionary = await StitchfallRoute.replay(self, room, _habits(frames)[habit], frames)
			if played["finished"]:
				won.append("%s %.1fs/%d" % [habit, played["time"], played["deaths"]])
		print("ROBOTS %d %s: %s" % [room + 1, StitchfallLevels.get_level(room)["name"], ", ".join(won) if not won.is_empty() else "-"])
	quit()


const SHAKY_TRIES: int = 8
const SHAKY_FRAMES: int = 4


func _shake_routes(first: int, last: int) -> void:
	for room: int in range(first, last + 1):
		var chapter: GDScript = StitchfallLevels.chapter_script(StitchfallLevels.chapter_ids[room / StitchfallLevels.CHAPTER_ROOMS])
		var route: String = chapter.ROUTES[room % StitchfallLevels.CHAPTER_ROOMS]["route"]
		var clean: int = 0
		var hit: int = 0
		for attempt: int in range(SHAKY_TRIES):
			var roll: RandomNumberGenerator = RandomNumberGenerator.new()
			roll.seed = 100 + attempt
			var steps: PackedStringArray = PackedStringArray()
			for entry: String in route.split(",", false):
				var parts: PackedStringArray = entry.strip_edges().split(":")
				steps.append("%d:%s" % [maxi(0, int(parts[0]) + roll.randi_range(-SHAKY_FRAMES, SHAKY_FRAMES)), parts[1]])
			var played: Dictionary = await StitchfallRoute.replay(self, room, ",".join(steps), 800)
			hit += 1 if played["deaths"] > 0 else 0
			clean += 1 if played["finished"] and played["deaths"] == 0 else 0
		print("SHAKY %d %s: %d of %d, %d unravelled" % [room + 1, StitchfallLevels.get_level(room)["name"], clean, SHAKY_TRIES, hit])


# Every habit as a route.
func _habits(frames: int) -> Dictionary[String, String]:
	var made: Dictionary[String, String] = {}
	for side: String in ["right", "left"]:
		made["hold %s" % side] = "0:+move_%s" % side
		made["hop %s" % side] = "0:+move_%s,%s" % [side, _every(40, frames, "jump")]
	for gap: int in SHIFT_EVERY:
		made["turn %d right" % gap] = "0:+move_right,%s" % _every(gap, frames, "shift")
	made["turn and hop"] = "0:+move_right,%s,%s" % [_every(50, frames, "shift"), _every(33, frames, "jump")]
	for dice: int in range(4):
		made["random %d" % dice] = _random(dice, frames)
	return made


func _every(gap: int, frames: int, what: String) -> String:
	var steps: PackedStringArray = PackedStringArray()
	for frame: int in range(gap, frames, gap):
		if what == "jump":
			steps.append("%d:+jump,%d:-jump" % [frame, frame + 20])
		else:
			steps.append("%d:%s" % [frame, what])
	return ",".join(steps)


func _random(dice: int, frames: int) -> String:
	var roll: RandomNumberGenerator = RandomNumberGenerator.new()
	roll.seed = 77 + dice
	var steps: PackedStringArray = PackedStringArray()
	var frame: int = 5
	while frame < frames:
		match roll.randi_range(0, 4):
			0, 1:
				steps.append("%d:-move_left,%d:+move_right" % [frame, frame])
			2:
				steps.append("%d:-move_right,%d:+move_left" % [frame, frame])
			3:
				steps.append("%d:+jump,%d:-jump" % [frame, frame + 18])
			4:
				steps.append("%d:shift" % frame)
		frame += roll.randi_range(12, 45)
	return ",".join(steps)
