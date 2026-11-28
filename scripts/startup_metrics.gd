extends RefCounted
## Lightweight browser startup marks; no gameplay state or controls are exposed.
static func mark(label: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if(window.midnightMark) window.midnightMark("+JSON.stringify(label)+");")
