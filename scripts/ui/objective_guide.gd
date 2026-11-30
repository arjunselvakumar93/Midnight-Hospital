extends Node
## Improved objective system for v1.1.0
## Provides clear, progressive guidance without spoiling puzzles
## Difficulty-aware hint timing for Story, Normal, Nightmare

signal objective_changed
signal hint_given

var current_objective := ""
var objective_history := []
var hint_level := 0  # 0=no hint, 1=general, 2=specific, 3=solution
var time_since_progress := 0.0
var chapter := 1
var difficulty := "Normal"
var paused_at := 0.0

# Difficulty-specific hint thresholds (in seconds)
var hint_thresholds = {
	"Story": [30, 60, 120],      # Gentle hints quickly
	"Normal": [90, 180, 300],    # Standard difficulty
	"Nightmare": [300, 600, 1000] # Minimal auto-hints
}

var objectives = {
	1: [
		"Find a way out of the reception area",
		"Locate the security office",
		"Recover the security access card",
		"Unlock the ward entrance",
		"Find the ward 103 key",
		"Restore emergency power",
		"Escape through the authorized exit"
	],
	2: [
		"Enter the surgical department",
		"Activate surgical equipment in order",
		"Restore the electrical circuit",
		"Find the surgical access badge",
		"Unlock the restricted stairwell",
		"Discover what happened in Surgery"
	],
	3: [
		"Navigate to the underground morgue",
		"Identify the mysterious subject",
		"Restore the generator systems",
		"Use acoustic evidence wisely",
		"Escape the morgue and move deeper"
	],
	4: [
		"Reach the research laboratory",
		"Access the neural observation records",
		"Make a critical choice about the evidence",
		"Override the containment system",
		"Discover Project Midnight's truth"
	],
	5: [
		"Reach the surface exit",
		"Survive the final encounter",
		"Make your evacuation choice",
		"Witness your ending"
	]
}

var hints = {
	1: {
		"Find a way out of the reception area": [
			"Look for ways to unlock the security gate",
			"Check the security office for tools or keys",
			"You'll need to solve a puzzle to access what you need"
		],
		"Locate the security office": [
			"Look for an office connected to the reception",
			"It should have a locked door you can examine",
			"Try to find something to unlock it nearby"
		],
		"Recover the security access card": [
			"The security office should have important items",
			"Look inside drawers or storage",
			"Use the found item to unlock the ward entrance"
		],
		"Unlock the ward entrance": [
			"You need a code or access card",
			"Check documents you've found for clues",
			"Try the security office key on locked doors"
		],
		"Find the ward 103 key": [
			"Look for it in areas you've unlocked",
			"Check under furniture or in containers",
			"Examine the nurse station carefully"
		],
		"Restore emergency power": [
			"Look for a fuse box or power switch",
			"You might need to gather materials first",
			"Check the utility room area"
		],
		"Escape through the authorized exit": [
			"Use your security access card",
			"Head to the main exit",
			"You'll need to unlock the final door"
		]
	},
	2: {
		"Enter the surgical department": [
			"Find the stairwell leading down",
			"The entrance should be locked - look for how to open it",
			"Check earlier chapters for access methods"
		],
		"Activate surgical equipment in order": [
			"Look for equipment that needs power",
			"Equipment might require a specific sequence",
			"Check for clues in the surgery preparation area"
		],
		"Restore the electrical circuit": [
			"Find circuit breaker panels",
			"They might have specific switches or connections",
			"Complete them in the right order"
		],
		"Find the surgical access badge": [
			"Check the surgical preparation area",
			"Look at equipment and workstations",
			"It should unlock restricted areas"
		],
		"Unlock the restricted stairwell": [
			"Use the access badge or key you found",
			"The stairwell should lead deeper into the hospital",
			"This opens the path to the next chapter"
		]
	}
}

func _ready() -> void:
	add_to_group("ui")

func _process(delta: float) -> void:
	# Don't count time when paused
	if get_tree().paused or paused_at > 0:
		return

	time_since_progress += delta

	# Get thresholds for current difficulty
	var thresholds = hint_thresholds.get(difficulty, hint_thresholds["Normal"])

	# Auto-hint progression based on difficulty
	if hint_level == 0 and time_since_progress > thresholds[0]:
		hint_level = 1
		hint_given.emit()
	elif hint_level == 1 and time_since_progress > thresholds[1]:
		hint_level = 2
		hint_given.emit()
	elif hint_level == 2 and time_since_progress > thresholds[2]:
		hint_level = 3
		hint_given.emit()

func set_objective(objective_text: String) -> void:
	if objective_text != current_objective:
		current_objective = objective_text
		objective_history.append(objective_text)
		hint_level = 0
		time_since_progress = 0.0
		objective_changed.emit()

func get_current_objective() -> String:
	return current_objective

func get_hint() -> String:
	if current_objective == "":
		return "Explore the area and look for objectives"

	var chapter_hints = hints.get(chapter, {})
	var objective_hints = chapter_hints.get(current_objective, [])

	if objective_hints.is_empty():
		return "Keep exploring - look for locked doors, documents, and interactive objects"

	if hint_level >= objective_hints.size():
		hint_level = objective_hints.size() - 1

	return objective_hints[hint_level] if hint_level < objective_hints.size() else objective_hints[-1]

func request_hint() -> void:
	hint_level += 1
	hint_given.emit()

func next_objective() -> void:
	var chapter_objectives = objectives.get(chapter, [])
	var current_index = chapter_objectives.find(current_objective)

	if current_index >= 0 and current_index < chapter_objectives.size() - 1:
		set_objective(chapter_objectives[current_index + 1])

func set_chapter(new_chapter: int) -> void:
	chapter = new_chapter
	current_objective = ""
	hint_level = 0

	# Auto-set first objective when entering chapter
	var chapter_objectives = objectives.get(chapter, [])
	if not chapter_objectives.is_empty():
		set_objective(chapter_objectives[0])

func set_difficulty(diff: String) -> void:
	if diff in hint_thresholds:
		difficulty = diff
	else:
		difficulty = "Normal"
	# Reset hint progress when difficulty changes
	hint_level = 0
	time_since_progress = 0.0
