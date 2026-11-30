extends SceneTree

var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		push_error("FAIL: " + label)
	else:
		print("PASS: " + label)

func run() -> void:
	var guide_script = load("res://scripts/ui/objective_guide.gd")
	var guide = guide_script.new()
	root.add_child(guide)
	check(guide.hint_thresholds.Story == [30, 60, 120], "Story hints use 30/60/120 second intervals")
	check(guide.hint_thresholds.Normal == [90, 180, 300], "Normal hint thresholds are present")
	check(guide.hint_thresholds.Nightmare == [300, 600, 1000], "Nightmare hint thresholds are present")
	guide.set_difficulty("Story")
	guide.set_chapter(1)
	guide.time_since_progress = 30.1
	guide._process(0.0)
	check(guide.hint_level == 1, "Story mode emits the first hint at its threshold")
	guide.time_since_progress = 60.1
	guide._process(0.0)
	check(guide.hint_level == 2, "Story mode advances to the second hint")
	guide.time_since_progress = 120.1
	guide._process(0.0)
	check(guide.hint_level == 3, "Story mode advances to the solution hint")
	check(not guide.get_hint().is_empty(), "First chapter objective has usable hint text")
	guide.free()

	var summaries = load("res://scripts/ui/document_summaries.gd").new()
	check(summaries.SUMMARIES.size() == 20, "All twenty campaign records have concise summaries")
	for doc_id in ["evacuation", "admission", "experiment", "incident", "nurse", "maintenance", "restricted", "director", "surgery_order", "surgery_circuit", "surgery_trial", "morgue_register", "morgue_workorder", "morgue_audio_log", "lab_protocol", "lab_transcript", "lab_audit", "final_protocol", "final_evidence", "consent_ledger"]:
		check(not summaries.get_summary(doc_id).get("summary", "").is_empty(), "Document summary exists: " + doc_id)

	var journal = load("res://scripts/ui/story_journal.gd").new()
	root.add_child(journal)
	summaries.add_to_journal(journal, "incident")
	check(journal.discovered_documents.has("incident"), "Discovered document is added to journal")
	check(journal.get_summary_for_document("incident") == summaries.get_summary("incident").summary, "Journal stores concise document summary")
	journal.free()

	var narration = load("res://scripts/ui/narration_system.gd").new()
	for clip_id in ["intro_1", "intro_2", "intro_3", "ghost_1", "ending_disclosure"]:
		check(narration.resolve_clip(clip_id).is_empty(), "Uncleared narration uses subtitle fallback: " + clip_id)
	narration.free()
	var cinematic_script = load("res://scripts/ui/cinematic_intro.gd")
	var opening_lines: PackedStringArray = cinematic_script.intro_lines(1)
	check(opening_lines.size() == 6, "Opening cinematic retains its six skippable story lines")
	check(cinematic_script.intro_lines(2).size() == 3 and "surgical" in " ".join(cinematic_script.intro_lines(2)).to_lower(), "Chapter 2 introduction explains its surgical location and objective")
	check(cinematic_script.intro_lines(3).size() == 3 and "morgue" in " ".join(cinematic_script.intro_lines(3)).to_lower(), "Chapter 3 introduction explains the morgue setting and investigation")
	check(cinematic_script.intro_lines(4).size() == 3 and "laboratory" in " ".join(cinematic_script.intro_lines(4)).to_lower(), "Chapter 4 introduction explains the research laboratory and decision")
	check(cinematic_script.intro_lines(5).size() == 3 and "surface" in " ".join(cinematic_script.intro_lines(5)).to_lower(), "Chapter 5 introduction explains the final surface objective")
	check(cinematic_script.intro_lines(0).is_empty(), "Unknown chapter does not reuse an unrelated cinematic")
	var campaign_store = load("res://scripts/campaign/campaign_store.gd").new()
	var v100_fixture_text := FileAccess.get_file_as_string("res://tests/fixtures/v1.0.0_campaign_save.json")
	var v100_state: Dictionary = campaign_store.decode(v100_fixture_text)
	check(not v100_state.is_empty() and campaign_store.valid(v100_state), "Preserved v1.0.0 campaign save fixture passes the current checksum/schema reader")
	var released_unlocks: Array = v100_state.get("unlocked", [])
	check(int(v100_state.get("current", 0)) == 2 and released_unlocks.size() == 2 and int(released_unlocks[0]) == 1 and int(released_unlocks[1]) == 2, "v1.0.0 chapter progress and unlocks survive current load")
	check(v100_state.get("checkpoints", {}).has("1") and v100_state.get("completed", {}).has("1"), "v1.0.0 checkpoint and completed-chapter records survive current load")
	check(v100_state.get("evidence") == ["incident", "admission"] and v100_state.get("health") == 83.0 and v100_state.get("battery") == 65.0, "v1.0.0 evidence and player state survive current load")

	var ghost = load("res://scripts/enemy/hollow_nurse_model.gd").new()
	root.add_child(ghost)
	await process_frame
	check(is_instance_valid(ghost.material_ghost), "Hollow Nurse creates its ghost material")
	check(ghost.material_ghost.albedo_color.a == 0.75, "Hollow Nurse starts with translucent material")
	ghost._set_ghost_alpha(0.0)
	check(ghost.material_ghost.albedo_color.a == 0.0, "Hollow Nurse fade can hide the model")
	ghost._set_ghost_alpha(0.75)
	check(ghost.material_ghost.albedo_color.a == 0.75, "Hollow Nurse fade can restore visibility")
	check(ghost.get_child_count() >= 6, "Hollow Nurse procedural model contains body features")
	ghost.free()

	var main_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(main_scene)
	await process_frame
	var session_ghost = main_scene.session.get_node("HollowNurse")
	check(session_ghost.main == main_scene, "Hollow Nurse binds to its owning game scene")
	check(session_ghost.player == main_scene.player, "Hollow Nurse receives the active player")
	check(session_ghost.chapter_id == 1, "Hollow Nurse reads the owning chapter")
	check(session_ghost.find_children("*", "CollisionShape3D", true, false).is_empty(), "Hollow Nurse has no collision body that can block progression")
	check(is_equal_approx(session_ghost.manifestation_probability(), 0.1), "Default supernatural manifestation chance is preserved")
	main_scene.mvp.set_meta("reduced_scares", true)
	check(is_equal_approx(session_ghost.manifestation_probability(), 0.025), "Reduced scare setting lowers manifestation frequency")
	main_scene.mvp.set_meta("reduced_scares", false)
	main_scene.player.position = session_ghost.position + Vector3(0, -1.4, 10)
	main_scene.resume()
	for frame in range(120):
		if session_ghost.manifestations > 0:
			break
		await physics_frame
	check(session_ghost.manifestations > 0, "Chapter 1 first supernatural encounter triggers within a two-second fixture window")
	check(session_ghost.model.visible and session_ghost.is_visible, "Natural encounter trigger displays the ghost model")
	session_ghost.manifestation_cooldown = 0.001
	var encounter_count := 0
	for chapter in session_ghost.encounter_designs:
		session_ghost.chapter_id = int(chapter)
		for definition in session_ghost.encounter_designs[chapter]:
			var fixture: Dictionary = definition.duplicate(true)
			fixture.location = session_ghost.player.global_position + Vector3(0, 1.4, -2)
			fixture.duration = 0.005
			session_ghost.can_manifest = true
			session_ghost.manifest_encounter(fixture)
			check(session_ghost.is_visible and session_ghost.model.visible, "Encounter %d manifests its visible model" % (encounter_count + 1))
			encounter_count += 1
			await create_timer(0.03).timeout
	check(encounter_count == 10, "All ten authored supernatural encounter fixtures execute")
	var journal_menu = main_scene.find_child("JournalMenu", true, false)
	check(journal_menu.journal == main_scene.session.journal, "Story So Far menu is bound to the active campaign journal")
	check(main_scene.session.collect("incident"), "Document collection succeeds through normal gameplay path")
	check(main_scene.session.journal.discovered_documents.has("incident"), "Collected record is automatically added to the journal")
	check("Security incident report" in main_scene.session.journal.evidence_collected, "Collected record updates the evidence list")
	journal_menu.open_journal()
	check(journal_menu.is_visible and journal_menu.content.get_child_count() > 0, "Story So Far opens with its overview content")
	journal_menu.close_journal()
	check(not journal_menu.is_visible, "Story So Far closes back to the pause menu")
	session_ghost.manifestations = 3
	session_ghost.encounters_seen = [0, 1]
	session_ghost.is_visible = true
	session_ghost.model.visible = true
	main_scene.session.cinematic_intro.played = true
	main_scene.session.reset()
	check(session_ghost.manifestations == 0 and session_ghost.encounters_seen.is_empty() and not session_ghost.is_visible, "New shift resets Hollow Nurse encounter state")
	check(not session_ghost.model.visible and session_ghost.current_state == "dormant", "New shift hides the ghost and restores its dormant state")
	check(main_scene.session.journal.discovered_documents.is_empty() and main_scene.session.journal.evidence_collected.is_empty(), "New shift clears discovered documents and journal evidence")
	check(not main_scene.session.cinematic_intro.played, "New shift re-arms the chapter introduction")
	main_scene.queue_free()

	print("PASS total: %d v1.1 regression assertions" % checks)
	quit(0)
