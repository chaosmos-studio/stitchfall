extends Node

## In preview builds only (tools/preview_build.sh): writes every frame over 60 ms and the memory to the phone's log.

var _last: int = 0
var _since: float = 0.0

func _process(delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var took: float = float(now - _last) / 1000.0
	if _last > 0 and took > 60.0:
		var scene: Node = get_tree().current_scene
		print("SLOW %d ms at %.1f s in %s" % [roundi(took), now / 1e6, String(scene.name) if scene != null else "no scene"])
	_last = now
	_since += delta
	if _since >= 10.0:
		_since = 0.0
		print("MEMORY textures %d MB, static %d MB, %d fps" % [roundi(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6),
			roundi(Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6), roundi(Engine.get_frames_per_second())])

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		_last = 0
