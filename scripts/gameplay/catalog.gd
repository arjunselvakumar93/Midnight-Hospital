extends RefCounted
## Fictional records and item definitions. Stable IDs support session progression.
const ITEMS := {
	"security_key": {"name":"Security office key", "icon":"KEY", "description":"Admissions spare. Opens the security office.", "unique":true},
	"access_card": {"name":"Director access card", "icon":"ID", "description":"Emergency egress authorization. Keep this card.", "unique":true},
	"fuse": {"name":"Emergency fuse", "icon":"FUSE", "description":"Ceramic cartridge for the utility panel.", "unique":true},
	"battery": {"name":"Flashlight battery", "icon":"BAT", "description":"Replaces the current cell and restores charge to 100%."},
	"medkit": {"name":"Medical kit", "icon":"+", "description":"Sterile dressings. Restores 45 health."},
	"wristband": {"name":"Subject wristband", "icon":"013", "description":"A torn band, warm despite the empty room.", "unique":true}
}
const DOCUMENTS := {
	"evacuation": {"name":"Hospital evacuation notice", "text":"00:00 / ALL DEPARTMENTS\n\nLeave personal effects. Do not use the main entrance: external security has sealed it. Admissions keeps a spare security-office key in the reception drawer. Emergency egress requires independent power and a director's access card.\n\nDo not wait for the public address system."},
	"admission": {"name":"Patient 013 admission record", "text":"WARD 101 / SUBJECT 013\n\nAdmitted without a referring physician. Subject reports hearing a second set of footsteps whenever alone.\n\nRestricted room 103 keypad: enter the four digits in the redlined transfer time on this record, without punctuation.\nTRANSFER AUTHORIZED: 03:17.\n\nThe night nurse has been told not to wake him."},
	"experiment": {"name":"Confidential neurological report", "text":"PROJECT MIDNIGHT / ROOM 103\n\nThe protocol does not suppress memory. It transfers the response to pain into a separate waking state. Subject 013 can now move while the primary state sleeps.\n\nThe technician describes the second state as 'the patient who stays'.\n\nDirector's card enclosed for emergency evacuation. Restore power in utility, then authorize the exit."},
	"incident": {"name":"Security incident report", "text":"SECURITY / SHUTDOWN 00:06\n\nEmergency bus isolated after an unexplained load from ward 103. A replacement cartridge is in utility supply storage. Insert it before energizing the panel.\n\nRestricted ward access is controlled locally by the 103 keypad. The transfer record is in room 101.\n\nCameras show an open door. The door log says it never opened."},
	"nurse": {"name":"Nurse's handwritten note", "text":"I left the admission record on 101's bedside cabinet. Security wants the transfer time, not the patient's number.\n\nIf the overhead lights fail, walk slowly and keep the torch low. There are supplies in these drawers.\n\nI counted the beds three times. There is still one more breath than there should be."},
	"maintenance": {"name":"Emergency electrical instructions", "text":"UTILITY / MANUAL RESTORATION\n\n1. Retrieve the spare ceramic fuse from the utility supply cabinet.\n2. Insert it in the vacant emergency-bus slot.\n3. Operate the panel again to restore the bus.\n4. Use a director-level card at the north exit authorization switch.\n\nKeep the spare clear of moisture. Never bridge a fuse socket."},
	"restricted": {"name":"Restricted access memorandum", "text":"SECURITY LEVEL THREE\n\nRoom 103 is excluded from routine rounds. A director-level card is stored with the classified report inside. Do not remove it from the hospital except during a declared emergency.\n\nThe four-digit local code follows the transfer time on the admission record. It is not the room number."},
	"director": {"name":"Director's final warning", "text":"To whoever is still on this floor:\n\nI ordered the doors sealed because I believed the experiment was contained. I was wrong.\n\nThe north exit can still be released with my card and emergency power. Once authorized, open the door and cross the vestibule.\n\nDo not take a final look into the ward. It learned that gesture from us."}
}
static func definition(id: String) -> Dictionary:
	if DOCUMENTS.has(id):
		return {"name":DOCUMENTS[id].name,"icon":"FILE","description":"Collected hospital record. Select to read again.","unique":true,"document":true}
	return ITEMS.get(id,preload("res://scripts/campaign/chapter_catalog.gd").definition(id))

static func is_document(id: String) -> bool:
	return DOCUMENTS.has(id) or preload("res://scripts/campaign/chapter_catalog.gd").DOCUMENTS.has(id)
static func document(id: String) -> Dictionary:
	return DOCUMENTS.get(id,preload("res://scripts/campaign/chapter_catalog.gd").DOCUMENTS.get(id,{}))
