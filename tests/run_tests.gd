## Runner de pruebas headless con código de salida real (skill godot-gdscript-headless-testing).
##   godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd [-- --filter=nombre]
## Sale con 1 si alguna prueba falla o muere por un error.
extends SceneTree

const DIRS: PackedStringArray = ["res://tests/unit", "res://tests/integration"]


func _initialize() -> void:
	await process_frame
	var fx := root.get_node_or_null("FX")
	if fx != null:
		fx.set("hit_stop_enabled", false)
	var filter := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--filter="):
			filter = arg.get_slice("=", 1)
	var total_pass := 0
	var total_fail := 0
	var report := PackedStringArray()
	for dir in DIRS:
		for file in DirAccess.get_files_at(dir):
			if not file.begins_with("test_") or file.get_extension() != "gd":
				continue
			if filter != "" and not file.contains(filter):
				continue
			var script := load(dir.path_join(file)) as GDScript
			var suite: RefCounted = script.new()
			suite.set("tree", self)
			for m in script.get_script_method_list():
				var name: String = m["name"]
				if not name.begins_with("test_"):
					continue
				suite.set("_current", "%s::%s" % [file.get_basename(), name])
				await suite.call("before_each")
				var ok: Variant = await suite.call(name)
				if ok != true:
					suite.set("failed", int(suite.get("failed")) + 1)
					report.append("%s::%s: no terminó (error de ejecución)" % [file.get_basename(), name])
				await suite.call("after_each")
				Engine.time_scale = 1.0
			var p: int = suite.get("passed")
			var f: int = suite.get("failed")
			total_pass += p
			total_fail += f
			print("%-28s %3d ok  %d fallos" % [file.get_basename(), p, f])
			for line: String in suite.get("failures"):
				report.append(line)
	for line in report:
		printerr("FALLO ", line)
	print("Results: %d passed, %d failed" % [total_pass, total_fail])
	quit(1 if total_fail > 0 or total_pass == 0 else 0)
