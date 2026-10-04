extends SceneTree

## Checks the claims in docs/research/GODOT_NOTES.md against the Godot this
## runs on, and prints one line for each. Run it after upgrading Godot:
##   godot --headless --path . --script res://tools/godot_notes_check.gd
## Exit code = claims that no longer hold.

var _failed := 0


func _initialize() -> void:
	print("Godot %s" % Engine.get_version_info()["string"])
	# Classes added since 4.3.
	for name: String in ["FoldableContainer", "AimModifier3D", "CopyTransformModifier3D", "ConvertTransformModifier3D", "TwoBoneIK3D", "FABRIK3D", "CCDIK3D", "Compositor", "CompositorEffect"]:
		_claim(ClassDB.class_exists(name), "class %s exists" % name)
	_claim(ClassDB.class_has_method("Resource", "duplicate_deep"), "Resource.duplicate_deep() exists")
	for property: String in ["mouse_behavior_recursive", "focus_behavior_recursive"]:
		_claim(_has_property("Control", property), "Control.%s exists (disable a whole branch at once)" % property)
	_claim(_returns("FileAccess", "store_string") == TYPE_BOOL, "FileAccess.store_string() returns bool")
	_claim(_argument_class("Shader", "set_default_texture_parameter", 1) == "Texture", "Shader.set_default_texture_parameter() takes a Texture, not a Texture2D")
	_claim(Quaternion() == Quaternion.IDENTITY, "Quaternion() is the identity")
	# Language features: each snippet must compile.
	_claim(_compiles("func f(prefix: String, ...values: Array) -> int:\n\treturn values.size()\n"), "variadic functions (...values: Array)")
	_claim(_compiles("@abstract\nclass_name NotesCheckAbstract\nextends RefCounted\n@abstract func f() -> int\n"), "@abstract classes and methods")
	# Lambdas capture a local by value: the caller's variable doesn't change.
	var hit := false
	var mark := func() -> void: hit = true
	mark.call()
	_claim(not hit, "a lambda can't reassign the caller's local (share a Dictionary or Array instead)")
	var shared := {"hit": false}
	(func() -> void: shared["hit"] = true).call()
	_claim(bool(shared["hit"]), "a lambda can change a Dictionary it captured")
	print("%s: %d claim(s) no longer hold" % ["PASS" if _failed == 0 else "FAIL", _failed])
	quit(_failed)


func _claim(holds: bool, what: String) -> void:
	if not holds:
		_failed += 1
	print("  %s  %s" % ["ok  " if holds else "FAIL", what])


func _has_property(class_name_: String, property: String) -> bool:
	for entry: Dictionary in ClassDB.class_get_property_list(class_name_):
		if str(entry["name"]) == property:
			return true
	return false


func _method(class_name_: String, method: String) -> Dictionary:
	for entry: Dictionary in ClassDB.class_get_method_list(class_name_):
		if str(entry["name"]) == method:
			return entry
	return {}


func _returns(class_name_: String, method: String) -> int:
	var entry := _method(class_name_, method)
	return int((entry["return"] as Dictionary)["type"]) if not entry.is_empty() else TYPE_NIL


func _argument_class(class_name_: String, method: String, index: int) -> String:
	var entry := _method(class_name_, method)
	if entry.is_empty() or (entry["args"] as Array).size() <= index:
		return ""
	return str(((entry["args"] as Array)[index] as Dictionary)["class_name"])


func _compiles(source: String) -> bool:
	var script := GDScript.new()
	script.source_code = source
	return script.reload() == OK
