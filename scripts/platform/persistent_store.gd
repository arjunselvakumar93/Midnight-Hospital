extends RefCounted
## Small synchronous Web records; native platforms retain Godot's file API.
const PREFIX="midnight-hospital:v1:"
const SECTIONS=["controls","comfort","audio","presentation"]
static func read(key: String) -> String:
	if not OS.has_feature("web"): return ""
	var script := "(()=>{try{return localStorage.getItem(%s)||'';}catch(_){return '';}})()" % JSON.stringify(PREFIX+key)
	var value: Variant=JavaScriptBridge.eval(script,true)
	return value if value is String and value.length()<=131072 else ""
static func write(key: String, text: String) -> bool:
	if not OS.has_feature("web") or text.length()>131072: return false
	var script := "(()=>{try{localStorage.setItem(%s,%s);return true;}catch(_){return false;}})()" % [JSON.stringify(PREFIX+key),JSON.stringify(text)]
	return accepted(JavaScriptBridge.eval(script,true))
static func erase(key: String) -> bool:
	if not OS.has_feature("web"): return false
	return accepted(JavaScriptBridge.eval("(()=>{try{localStorage.removeItem(%s);return true;}catch(_){return false;}})()" % JSON.stringify(PREFIX+key),true))
static func accepted(value: Variant) -> bool:
	# Some engine Web bridge versions return JS booleans as integer variants.
	return value if value is bool else (value is int and value==1)
static func supported() -> bool:
	if not OS.has_feature("web"): return true
	return write("probe","1") and erase("probe")
static func load_config(config: ConfigFile, path: String) -> Error:
	if not OS.has_feature("web"): return config.load(path)
	var text := read("settings")
	if text.is_empty(): return ERR_FILE_NOT_FOUND
	var parser := JSON.new()
	if parser.parse(text)!=OK or not parser.data is Dictionary: return ERR_PARSE_ERROR
	var data: Dictionary=parser.data
	if data.get("version")!=1 or not data.get("sections") is Dictionary: return ERR_PARSE_ERROR
	for section in data.sections:
		if section not in SECTIONS or not data.sections[section] is Dictionary: return ERR_PARSE_ERROR
		for key in data.sections[section]: config.set_value(section,str(key),data.sections[section][key])
	return OK
static func save_config(config: ConfigFile, path: String) -> Error:
	if not OS.has_feature("web"): return config.save(path)
	var sections: Dictionary={}
	for section in config.get_sections():
		if section not in SECTIONS: continue
		sections[section]={}
		for key in config.get_section_keys(section): sections[section][key]=config.get_value(section,key)
	return OK if write("settings",JSON.stringify({"version":1,"sections":sections})) else ERR_FILE_CANT_WRITE
