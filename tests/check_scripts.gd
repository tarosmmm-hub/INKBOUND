## Carga y compila todos los .gd del proyecto con los autoloads registrados.
## godot --headless --path . --script res://tests/check_scripts.gd
extends SceneTree


func _initialize() -> void:
	var broken := 0
	var files := _collect("res://")
	for path in files:
		var script := load(path) as Script
		if script == null or not (script.can_instantiate() or script.is_abstract()):
			broken += 1
			printerr("ROTO ", path)
	print("Scripts revisados: %d, rotos: %d" % [files.size(), broken])
	quit(1 if broken > 0 else 0)


func _collect(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() == "gd":
			out.append(dir.path_join(f))
	for sub in DirAccess.get_directories_at(dir):
		if not sub.begins_with(".") and sub != "art_source":
			out.append_array(_collect(dir.path_join(sub)))
	return out
