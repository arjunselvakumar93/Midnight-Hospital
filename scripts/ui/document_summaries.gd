extends RefCounted
## Short, objective-focused summaries for the authored campaign records.

const Catalog = preload("res://scripts/gameplay/catalog.gd")
const SUMMARIES := {
	"evacuation": "External security sealed the main entrance. The security drawer contains a spare key; emergency egress needs power and a director's card.",
	"admission": "Subject 013 was admitted without a referring physician. The restricted keypad uses the transfer time, 03:17.",
	"experiment": "Project Midnight created a second waking state in Subject 013. Restore utility power, then use the enclosed director's card at the exit.",
	"incident": "An unexplained ward load isolated the emergency bus. Find the utility fuse; Room 103 uses the transfer record's code.",
	"nurse": "The admission record is in Room 101. The note warns that the hospital's bed count does not match what the nurse hears.",
	"maintenance": "Install the spare fuse, operate the utility panel, then authorize the north exit with the director's card.",
	"restricted": "Room 103's code comes from the transfer time, not its room number. The director's card is stored with the classified report.",
	"director": "The director admits the experiment escaped containment. Restore power, use the director's card and cross the north vestibule.",
	"surgery_order": "Prime Theatre A ventilation before Theatre B perfusion. The recovery monitor still registers a pulse.",
	"surgery_circuit": "After both theatre systems run, restore circuit B, then A, then C. Find the stair key in restricted medical storage.",
	"surgery_trial": "The surgical intervention failed: Subject 013 is one identity across two waking states. The remaining records are below in the morgue.",
	"morgue_register": "Subject 013's intake record contains conflicting names. Confirm the subject number, not the timestamp, to release the chamber.",
	"morgue_workorder": "The generator sequence is cooling, fuel, then output. The Listener follows vibration through open corridors.",
	"morgue_audio_log": "The Listener reacts to running, impacts and machinery, but sound weakens behind insulated doors. Crouched movement was below its threshold.",
	"lab_protocol": "Ground the cradle, route the carrier signal, then close containment. Reversing the sequence causes feedback.",
	"lab_transcript": "The waking patient and unresponsive body share one memory and one identity. The Listener follows disturbance rather than identifying a quiet person.",
	"lab_audit": "The ethics board never approved a second induced state. Preserve the archive with the original consent ledger and adverse-event timeline.",
	"final_protocol": "The surface lift requires its lower service key and a local power reset. The intercom reaches a one-way street relay.",
	"final_evidence": "Subject 013 never left. The hospital treated alternating states as separate cases; the original consent ledger belongs with the record.",
	"consent_ledger": "No consent was recorded for induced-state testing. The director continued after suspension and ordered the original ledger sealed."
}

func get_summary(doc_id: String) -> Dictionary:
	var document := Catalog.document(doc_id)
	if document.is_empty():
		return {"title": "Unknown Document", "summary": "This document contains important information.", "narrator": null}
	return {
		"title": document.get("name", "Unknown Document"),
		"summary": SUMMARIES.get(doc_id, "Read the record for details."),
		"narrator": null
	}

func add_to_journal(journal: Node, doc_id: String) -> void:
	if not is_instance_valid(journal):
		return
	var source := Catalog.document(doc_id)
	var summary := get_summary(doc_id)
	if source.is_empty():
		return
	journal.add_document(doc_id, summary.title, source.get("text", ""), summary.summary)

func queue_narration(narration: Node, doc_id: String) -> void:
	var summary := get_summary(doc_id)
	var clip_id := str(summary.get("narrator", ""))
	if not clip_id.is_empty() and is_instance_valid(narration):
		narration.queue_narration(summary.summary, "narrator", maxf(2.0, summary.summary.length() / 30.0), clip_id)
