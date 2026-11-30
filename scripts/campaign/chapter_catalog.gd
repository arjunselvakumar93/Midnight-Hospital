extends RefCounted
## Fictional department records; original eight demo records retain their IDs/text.
const ITEMS={
 'surgical_card':{'name':'Sterile access badge','icon':'ID','description':'Surgical storage authorization.','unique':true,'chapter':2},
 'sterile_key':{'name':'Stairwell isolation key','icon':'KEY','description':'Release the emergency stair after restoring surgical power.','unique':true,'chapter':2},
 'morgue_service_key':{'name':'Morgue service key','icon':'KEY','description':'Unlock the generator and maintenance access.','unique':true,'chapter':3}}
const DOCUMENTS={
 'surgery_order':{'name':'Surgical preparation order','chapter':2,'text':'SURGICAL PREPARATION / STERILE TRANSFER\nRead this before taking the sterile badge from reception. Prime VENTILATION in Theatre A before starting PERFUSION in Theatre B. Never reverse the order.\nRecovery has lost its last patient. Its monitor still counts a pulse.'},
 'surgery_circuit':{'name':'Electrical isolation schedule','chapter':2,'text':'EMERGENCY STAIR / RESTORATION\nAfter both theatre systems are online, close circuit B, then A, then C. Incorrect sequencing trips the relay; begin again at B. The stair isolation key is in restricted medical storage; its door accepts the sterile badge.\nKeep the transfer trial record as evidence before leaving.'},
 'surgery_trial':{'name':'Midnight surgical trial','chapter':2,'text':'PROJECT MIDNIGHT / SURGICAL CORRELATION\nThe ward report was correct: the protocol transfers a response to pain into a separate waking state. We found no tumour, no lesion to remove. Subject 013 is the same identity across both states.\nThe surgical intervention failed. Morgue reception holds the identification ledger. The director moved the remaining work underground.'},
 'morgue_register':{'name':'Morgue identification register','chapter':3,'text':'MORGUE INTAKE / NIGHT SHIFT\nSubject 013 arrived under two names. The printed record says the body was received at 00:13; the handwritten correction says it was never physically delivered.\nThe refrigerated chamber latch accepts the confirmed subject number. Do not use the intake timestamp.'},
 'morgue_workorder':{'name':'Generator work order','chapter':3,'text':'MAINTENANCE / NO. 4 GENERATOR\nRestore COOLING first, then PRIME FUEL, then CLOSE the output breaker. A warm chamber damages the records. The listener follows vibration through open service corridors; do not run past the inspection room.'},
 'morgue_audio_log':{'name':'Acoustic observation log','chapter':3,'text':'PROJECT MIDNIGHT / AUDITORY RESPONSE\nSubject 013 has an inconsistent visual response. Low speech is missed; running, metal impacts and operating machinery produce immediate orientation.\nThe signal decays behind the insulated chamber doors. Crouched movement fell below the observed threshold. The Listener searched the last noise location, then returned to its route.'}}
static func definition(id: String) -> Dictionary:
 if DOCUMENTS.has(id):return {'name':DOCUMENTS[id].name,'icon':'FILE','description':'Collected department record. Select to read.','unique':true,'document':true,'chapter':DOCUMENTS[id].chapter}
 return ITEMS.get(id,{})
