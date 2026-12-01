extends Node
## Story journal for v1.1.0
## Tracks story progress, documents, characters, and evidence

signal journal_updated

var entries := {}
var discovered_documents := {}
var character_notes := {}
var evidence_collected := []
var current_chapter := 1
var chapter_summaries := {
	1: "You awaken in an abandoned hospital with no memory. The emergency signals have gone silent. Something continues behind locked doors.",
	2: "The surgical department reveals unsettling evidence of ongoing medical procedures. The hospital was not abandoned.",
	3: "Underground, the morgue holds bodies from the night staff. The scope of Project Midnight becomes apparent.",
	4: "The research laboratory contains the truth about neural observation experiments. Your involvement may not be accidental.",
	5: "The final escape route leads toward truth or containment. Your choices determine what the world learns."
}

func _ready() -> void:
	name = "StoryJournal"
	add_to_group("ui")

func add_entry(key: String, title: String, content: String) -> void:
	entries[key] = {
		"title": title,
		"content": content,
		"discovered_at": get_tree().get_frame() if get_tree() else 0
	}
	journal_updated.emit()

func add_document(doc_id: String, title: String, content: String, summary: String = "") -> void:
	discovered_documents[doc_id] = {
		"title": title,
		"full_content": content,
		"summary": summary if summary else content.substr(0, 150),
		"discovered_at": get_tree().get_frame() if get_tree() else 0
	}
	journal_updated.emit()

func add_character(character: String, notes: String) -> void:
	character_notes[character] = notes
	journal_updated.emit()

func add_evidence(evidence_name: String) -> void:
	if evidence_name not in evidence_collected:
		evidence_collected.append(evidence_name)
		journal_updated.emit()

func get_chapter_summary() -> String:
	return chapter_summaries.get(current_chapter, "")

func set_chapter(chapter: int) -> void:
	current_chapter = chapter
	# Auto-add chapter entry
	add_entry("chapter_%d" % chapter, "Chapter %d" % chapter, chapter_summaries.get(chapter, ""))

func reset(chapter: int = -1) -> void:
	entries.clear()
	discovered_documents.clear()
	character_notes.clear()
	evidence_collected.clear()
	if chapter > 0:
		current_chapter = chapter
	set_chapter(current_chapter)

func get_summary_for_document(doc_id: String) -> String:
	var doc = discovered_documents.get(doc_id)
	return doc["summary"] if doc else ""

func get_full_document(doc_id: String) -> String:
	var doc = discovered_documents.get(doc_id)
	return doc["full_content"] if doc else ""

func get_all_entries() -> Dictionary:
	return entries.duplicate()

func get_discovered_count() -> int:
	return discovered_documents.size() + evidence_collected.size()
