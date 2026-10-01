extends SceneTree

## Draws the game's icon (a monitor showing "1 HP", live) and saves it:
##   godot --path . --script res://tools/make_icon.gd -- icon.png
class Icon:
	extends Control

	func _draw() -> void:
		var extent := size.x
		var unit := extent / 512.0
		# The set: a dark casing with rounded corners.
		var casing := StyleBoxFlat.new()
		casing.bg_color = Color("1c1730")
		casing.set_corner_radius_all(roundi(92 * unit))
		draw_style_box(casing, Rect2(Vector2.ZERO, size))
		# The glass.
		var glass := StyleBoxFlat.new()
		glass.bg_color = Color("0a0812")
		glass.border_color = BroadcastTheme.MAGENTA
		glass.set_border_width_all(roundi(10 * unit))
		glass.set_corner_radius_all(roundi(60 * unit))
		draw_style_box(glass, Rect2(Vector2(40, 40) * unit, Vector2(432, 432) * unit))
		# Scanlines.
		for line in range(24):
			draw_rect(Rect2(64 * unit, (70 + line * 16) * unit, 384 * unit, 4 * unit), Color(1, 1, 1, 0.035))
		var font := BroadcastTheme.HEADLINE_FONT
		# "1", huge, with a magenta shadow, and "HP" beside it.
		draw_string(font, Vector2(96, 388) * unit + Vector2(8, 8) * unit, "1", HORIZONTAL_ALIGNMENT_LEFT, -1.0, roundi(330 * unit), BroadcastTheme.MAGENTA)
		draw_string(font, Vector2(96, 388) * unit, "1", HORIZONTAL_ALIGNMENT_LEFT, -1.0, roundi(330 * unit), BroadcastTheme.GOLD)
		draw_string(font, Vector2(250, 388) * unit + Vector2(5, 5) * unit, "HP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, roundi(150 * unit), BroadcastTheme.MAGENTA)
		draw_string(font, Vector2(250, 388) * unit, "HP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, roundi(150 * unit), BroadcastTheme.GOLD)
		# The live light.
		draw_circle(Vector2(292, 122) * unit, 20 * unit, BroadcastTheme.LIVE_RED)
		draw_string(font, Vector2(324, 140) * unit, "LIVE", HORIZONTAL_ALIGNMENT_LEFT, -1.0, roundi(50 * unit), Color("f4ecff"))


func _initialize() -> void:
	_run()


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var icon := Icon.new()
	icon.size = Vector2(512, 512)
	viewport.add_child(icon)
	for frame in range(6):
		await process_frame
	viewport.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()
