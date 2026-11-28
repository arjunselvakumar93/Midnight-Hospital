extends RefCounted
signal changed
const Catalog = preload("res://scripts/gameplay/catalog.gd")
var contents: Dictionary = {}
func count(id: String) -> int:
	return int(contents.get(id,0))
func add(id: String, amount: int = 1) -> bool:
	var data := Catalog.definition(id)
	if data.is_empty() or amount <= 0 or (data.get("unique",false) and count(id)>0):
		return false
	contents[id] = 1 if data.get("unique",false) else count(id)+amount
	changed.emit()
	return true
func consume(id: String) -> bool:
	if count(id)<1:
		return false
	contents[id] -= 1
	if contents[id] == 0:
		contents.erase(id)
	changed.emit()
	return true
func use(id: String, player: Node) -> bool:
	if id == "battery" and count(id)>0 and player.battery<99.5:
		player.battery = 100
		return consume(id)
	if id == "medkit" and count(id)>0 and player.health<100 and player.health>0:
		player.heal(45)
		return consume(id)
	return false
func documents_found() -> int:
	var total := 0
	for id in contents:
		if Catalog.DOCUMENTS.has(id):
			total += 1
	return total
func reset() -> void:
	contents.clear()
	changed.emit()
