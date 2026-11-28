extends Node
## Browser lifecycle only. Does not change desktop movement or puzzle rules.
var main: Node
var browser_callback: JavaScriptObject
func _ready() -> void:
	if not OS.has_feature("web"):
		return
	browser_callback = JavaScriptBridge.create_callback(_browser_event)
	JavaScriptBridge.get_interface("window").midnightBrowserEvent = browser_callback
	JavaScriptBridge.eval("window.midnightBlur = () => window.midnightBrowserEvent('blur'); window.midnightUnlock = () => { if (!document.pointerLockElement) window.midnightBrowserEvent('unlock'); }; window.addEventListener('blur', window.midnightBlur); document.addEventListener('pointerlockchange', window.midnightUnlock); window.midnightRuntimeReady = true;")
	if OS.has_feature("web_test"):
		var probe = preload("res://scripts/web_test_probe.gd").new()
		probe.main = main
		add_child(probe)
	preload("res://scripts/startup_metrics.gd").mark("scene_ready")
	await RenderingServer.frame_post_draw
	preload("res://scripts/startup_metrics.gd").mark("first_frame")
func _browser_event(args: Array) -> void:
	if args.size()>0 and main.started and main.player.active and not main.session.ended:
		main.pause_game()
func return_to_launcher() -> void:
	main.pause_game()
	JavaScriptBridge.eval("if (window.midnightReturnToLauncher) window.midnightReturnToLauncher();")
func _exit_tree() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.removeEventListener('blur',window.midnightBlur); document.removeEventListener('pointerlockchange',window.midnightUnlock);")
