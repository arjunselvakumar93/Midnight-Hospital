extends Node
## Document summary system for v1.1.0
## Maps documents to concise summaries and narration

var summaries = {
	# Chapter 1 documents
	"incident": {
		"title": "Incident Report",
		"summary": "Emergency shutdown initiated at midnight. All medical staff checked out. Facility sealed by authorities. Subject entries show no exit records.",
		"narrator": "incident_summary"
	},
	"security_key": {
		"title": "Security Office",
		"summary": "Access granted to ward and facilities. This key is essential for further exploration.",
		"narrator": null
	},
	# Chapter 2 documents
	"surgical_log": {
		"title": "Surgical Log",
		"summary": "Procedures documented without patient consent. Neural electrode installations ongoing. Subject 013 remains stable. Research continued under Project Midnight.",
		"narrator": "surgical_summary"
	},
	# Chapter 3 documents
	"morgue_records": {
		"title": "Morgue Records",
		"summary": "Subject intake continues despite shutdown. Night shift staff conducted final intake. All bodies labeled as research subjects. Project Midnight persists.",
		"narrator": "morgue_summary"
	},
	# Chapter 4 documents
	"experiment": {
		"title": "Project Midnight Report",
		"summary": "Neural observation experiments on conscious subjects. Subject 013 shows resistance and survival. Experiment objectives classified. Director authorized containment protocols.",
		"narrator": "experiment_summary"
	},
	"access_card": {
		"title": "Director's Card",
		"summary": "Clearance for all facilities including containment and exit authorization. The director controlled Project Midnight's fate.",
		"narrator": null
	},
	"wristband": {
		"title": "Subject Wristband",
		"summary": "Identification 013. This is you. The hospital trapped you here.",
		"narrator": "wristband_summary"
	},
}

func get_summary(doc_id: String) -> Dictionary:
	"""Get summary and metadata for a document"""
	return summaries.get(doc_id, {
		"title": "Unknown Document",
		"summary": "This document contains important information.",
		"narrator": null
	})

func add_to_journal(journal: Node, doc_id: String) -> void:
	"""Add a discovered document to the journal"""
	var summary = get_summary(doc_id)

	journal.add_document(
		doc_id,
		summary.get("title", "Unknown"),
		"Full document content",  # Could be expanded with full text
		summary.get("summary", "")
	)

func queue_narration(narration: Node, doc_id: String) -> void:
	"""Queue narration for a document summary"""
	var summary = get_summary(doc_id)

	if summary.get("narrator") and narration:
		narration.queue_narration(
			summary.get("summary", ""),
			"narrator",
			maxf(2.0, summary.get("summary", "").length() / 30.0)
		)
