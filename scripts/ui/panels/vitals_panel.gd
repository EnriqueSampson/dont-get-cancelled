class_name VitalsPanel
extends PanelContainer

## One contestant's monitor: health, what they'd pay if the episode ended
## now, and what the card in hand would do to them.

signal picked

## The contestant's head and shoulders, drawn as their figure on the stage
## is, with their number on their chest.
class Portrait:
	extends Control
	var contestant: Contestant
	var number := 1

	func _init() -> void:
		custom_minimum_size = Vector2(30, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if contestant == null:
			return
		var look := StageView.look_of(contestant)
		var gone := not contestant.is_alive()
		var shade := func(base: Color) -> Color:
			return Color(base.v * 0.6, base.v * 0.6, base.v * 0.6) if gone else base
		var colours: Dictionary = StageView.WardrobeArt.body(look)
		draw_rect(Rect2(1.0, 30.0, 28.0, 10.0), shade.call(colours["torso"]))
		draw_rect(Rect2(9.0, 30.5, 12.0, 9.5), shade.call(StageView.WardrobeArt.BIB))
		draw_rect(Rect2(10.0, 31.0, 10.0, 9.0), shade.call(colours["suit"]))
		draw_string(BroadcastTheme.HEADLINE_FONT, Vector2(10.0, 39.5), str(number), HORIZONTAL_ALIGNMENT_CENTER, 10.0, 9, Color("07060c"))
		var face := "calm"
		if contestant.escaped:
			face = "calm"
		elif gone:
			face = "dead"
		elif contestant.fainted:
			face = "out"
		elif contestant.hp == 1:
			face = "scared"
		elif float(contestant.hp) / contestant.max_hp <= 0.3:
			face = "low"
		StageView.WardrobeArt.paint_head(self, Vector2(15.0, 20.0), look, face, shade)

const DRAIN_SECONDS := 0.35

var _contestant: Contestant
## Their camera is covered: the monitor has nothing to show.
var no_signal := false
## The orientation is pointing at this monitor: its rim is gold.
var coached := false:
	set(value):
		if coached != value:
			coached = value
			add_theme_stylebox_override("panel", _rim(false))
## Their face and number, matching their figure on the stage.
## What the monitor says when its chair is empty (a group smaller than the
## wall), or "" to hide the monitor instead. The control room's wall has a
## set for every chair, so it says so; the flat screen closes up.
var empty_chair := ""
## Whether a card is in hand and being aimed: the description of who they are
## stays out of the way meanwhile (set_aiming()).
var aiming := false
var _about_text := ""
## Whether the monitor is showing an empty chair.
var empty := false
var _box: VBoxContainer
var _empty: Label
var _chip: Portrait
var _name: Label
var _quirk: Label
var _perk: Label
var _bar: ProgressBar
var _fill := StyleBoxFlat.new()
var _hp: Label
var _outlook: Label
## What they would bring in if the episode ended now, beside the multiplier.
var _pays: Label
var _next: Label
var _status: Label
var _preview: Label
## The One-Man Show's: his nerve, and what he means to do this room.
var _nerve_bar: ProgressBar
var _nerve_fill := StyleBoxFlat.new()
var _nerve: Label
var _will: Label
## In the One-Man Show, a line saying his file is a click away.
var _file: Label
## A note in place of a contestant (show_note): a heading and a few lines.
var _note_box: VBoxContainer
var _note_title: Label
var _note_body: Label
var _flash: Label
var _bar_tween: Tween
var _flash_tween: Tween


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", _rim(false))
	gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			picked.emit())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_box = box
	_empty = Label.new()
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.add_theme_font_override("font", BroadcastTheme.HEADLINE_FONT)
	_empty.add_theme_font_size_override("font_size", 22)
	_empty.add_theme_color_override("font_color", BroadcastTheme.TEXT.darkened(0.15))
	_empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_empty.visible = false
	add_child(_empty)
	var title := HBoxContainer.new()
	title.add_theme_constant_override("separation", 8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title)
	_chip = Portrait.new()
	title.add_child(_chip)
	_name = _label(title, 22, BroadcastTheme.TEXT, true)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var about := HBoxContainer.new()
	about.add_theme_constant_override("separation", 8)
	about.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(about)
	_perk = _label(about, 13, BroadcastTheme.CYAN)
	_perk.autowrap_mode = TextServer.AUTOWRAP_OFF
	_quirk = _label(about, 12, BroadcastTheme.MUTED)
	_quirk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = 16
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.6)
	back.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("background", back)
	_fill.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("fill", _fill)
	box.add_child(_bar)
	var health := HBoxContainer.new()
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(health)
	_hp = _label(health, 18, BroadcastTheme.TEXT, true)
	_hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flash = _label(health, 22, BroadcastTheme.DANGER, true)
	_flash.autowrap_mode = TextServer.AUTOWRAP_OFF
	_flash.modulate.a = 0.0
	_nerve_bar = ProgressBar.new()
	_nerve_bar.show_percentage = false
	_nerve_bar.custom_minimum_size.y = 12
	_nerve_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nerve_bar.add_theme_stylebox_override("background", back)
	_nerve_fill.set_corner_radius_all(3)
	_nerve_fill.bg_color = BroadcastTheme.MAGENTA.lightened(0.15)
	_nerve_bar.add_theme_stylebox_override("fill", _nerve_fill)
	_nerve_bar.visible = false
	box.add_child(_nerve_bar)
	_nerve = _label(box, 16, BroadcastTheme.MAGENTA.lightened(0.35), true)
	_nerve.visible = false
	var worth := HBoxContainer.new()
	worth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(worth)
	_outlook = _label(worth, 15, BroadcastTheme.GOLD, true)
	_outlook.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pays = _label(worth, 18, BroadcastTheme.GOLD, true)
	_pays.autowrap_mode = TextServer.AUTOWRAP_OFF
	_pays.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_next = _label(box, 12, BroadcastTheme.GOLD.darkened(0.25))
	_will = _label(box, 15, BroadcastTheme.CYAN, true)
	_will.visible = false
	_file = _label(box, 12, BroadcastTheme.MUTED)
	_file.visible = false
	_status = _label(box, 12, BroadcastTheme.MAGENTA.lightened(0.3))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	_preview = _label(box, 14, BroadcastTheme.TEXT, true)
	# Room for two lines, so the monitor doesn't grow when a preview appears.
	_preview.custom_minimum_size.y = 46
	_preview.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_note_box = VBoxContainer.new()
	_note_box.add_theme_constant_override("separation", 8)
	_note_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note_box.visible = false
	add_child(_note_box)
	_note_title = _label(_note_box, 20, BroadcastTheme.GOLD, true)
	_note_body = _label(_note_box, 16, BroadcastTheme.TEXT)


## Shows `contestant` as they are now (null hides the monitor). With
## `animate`, the health bar drains to the new value instead of jumping.
func show_contestant(contestant: Contestant, episode: Episode, animate := false) -> void:
	_contestant = contestant
	_note_box.visible = false
	visible = contestant != null or not empty_chair.is_empty()
	_box.visible = contestant != null
	_empty.visible = contestant == null
	empty = contestant == null and visible
	if contestant == null:
		_empty.text = empty_chair
		tooltip_text = ""
		return
	var sponsors := episode.sponsors
	_chip.contestant = contestant
	_chip.number = episode.his_number if episode.solo else episode.contestants.find(contestant) + 1
	_chip.queue_redraw()
	_name.text = contestant.display_name.to_upper()
	# A long name is set smaller so it stays on one line beside the portrait.
	_name.add_theme_font_size_override("font_size", 17 if contestant.display_name.length() > 15 else 22)
	# A defiant contestant's grudge matters more than what they do for a living.
	var restless := contestant.defiance > 0 and contestant.is_alive()
	# How defiant, by name and in dots: the name says what kind of trouble.
	# What they're planning for the next room, if anything: the threat, shown.
	var planning := ""
	if episode.act_chance(contestant) > 0.0:
		planning = "  ·  NEXT ROOM: %s" % Content.ACT_WORDS.get(contestant.plan, "") if not contestant.plan.is_empty() else "  ·  QUIET FOR NOW"
	_quirk.text = "%s %s%s" % [str(Content.defiance_tier(contestant.defiance).get("name", "DEFIANCE")), "●".repeat(mini(contestant.defiance, 8)), planning] if restless else contestant.quirk
	_quirk.add_theme_color_override("font_color", BroadcastTheme.MAGENTA.lightened(0.25) if restless else BroadcastTheme.MUTED)
	var prop := str(Content.GEAR[contestant.gear]["name"]) if not contestant.gear.is_empty() else ""
	_perk.text = "  ·  ".join(PackedStringArray([contestant.perk_name(), prop]).duplicate() if contestant.perk != "plain" and not prop.is_empty() else PackedStringArray([contestant.perk_name() if contestant.perk != "plain" else prop]))
	_perk.visible = contestant.perk != "plain" or not prop.is_empty()
	_about_text = about(contestant, episode)
	tooltip_text = "" if aiming else _about_text
	var hp := maxi(0, contestant.hp)
	_bar.max_value = contestant.max_hp
	if _bar_tween != null:
		_bar_tween.kill()
	if animate and is_inside_tree() and not is_equal_approx(_bar.value, hp):
		_bar_tween = create_tween()
		_bar_tween.tween_method(_set_bar, _bar.value, float(hp), DRAIN_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_set_bar(hp)
	_hp.text = "HP %d / %d" % [hp, contestant.max_hp] if contestant.is_alive() else ("ESCAPED" if contestant.escaped else "DECEASED")
	no_signal = contestant.hidden and contestant.is_alive()
	_bar.modulate.a = 0.0 if no_signal else 1.0
	if no_signal:
		# A star has covered the camera: no health, no payout, no odds.
		_hp.text = "HP ?  / %d" % contestant.max_hp
		_outlook.text = "NO SIGNAL"
		_pays.text = ""
		_next.text = "camera covered until the next room"
		_status.text = ""
		modulate = Color(1, 1, 1, 1)
		return
	# The multiplier on the left, what it comes to on the right; under them,
	# in small print, how to do better.
	_pays.text = LiveBadge.short_count(episode.payout(contestant))
	_pays.tooltip_text = "What they bring in if the episode ended now."
	if contestant.is_alive():
		var scared := episode.nailbiter(contestant)
		var multiplier := Content.close_call_multiplier(contestant.hp, contestant.max_hp, sponsors, scared)
		_outlook.text = "x%s  %s" % [number(multiplier), Content.close_call_label(multiplier) if contestant.hp != 1 or scared else "SAFELY AT 1 HP"]
		# The ladder: how far down the next, better multiplier is, and what the
		# jackpot is waiting for.
		var next_hp := Content.next_close_call_hp(contestant.hp, contestant.max_hp, sponsors, scared)
		_next.text = "next: x%s at %d HP" % [number(Content.close_call_multiplier(next_hp, contestant.max_hp, sponsors, scared)), next_hp] if next_hp > 0 else "as close as it gets"
		if contestant.hp == 1 and not scared:
			_next.text = "x%s if they survive a scare first" % number(Content.close_call_multiplier(1, contestant.max_hp, sponsors, true))
		if contestant.gasp > 0.0:
			_next.text += "  ·  gasp +%d%%" % roundi(contestant.gasp * 100.0)
		if contestant.hype > 0.0:
			_next.text += "  ·  ovation +%d%%" % roundi(contestant.hype * 100.0)
	else:
		_outlook.text = "GOT AWAY" if contestant.escaped else "DIED ON AIR"
		_next.text = "no close call for an escape" if contestant.escaped else "the shock of it, once"
	var status := PackedStringArray()
	if episode.cut_in_could_kill(contestant):
		status.append("⚠ DESK %02d'S CUT-IN COULD KILL" % int(episode.cut_in["desk"]))
	if contestant.protected:
		status.append("MUST SURVIVE")
	if contestant == episode.closeup:
		status.append("◉ CLOSE-UP")
	if contestant == episode.favourite:
		status.append("♥ AUDIENCE FAVOURITE")
	if contestant.is_star():
		status.append("★ STAR")
	if contestant.legend > 0:
		status.append("LEGEND +%d%%" % roundi(Content.LEGEND_BONUS * contestant.legend * 100.0))
	if contestant.running:
		status.append("RUNNING: HIT THEM OR THEY ESCAPE")
	if contestant.on_segment:
		status.append("AD BREAK")
	if contestant.fainted:
		status.append("OUT COLD")
	if contestant.shielded:
		status.append("SHIELDED")
	if contestant.bleed > 0:
		status.append("BLEEDING %d" % contestant.bleed)
	if contestant.wet:
		status.append("WET")
	if episode.is_terrified(contestant):
		status.append("TERRIFIED")
	if contestant.chill > 0:
		status.append("CHILLED +%d" % contestant.chill)
	if contestant.hits_here > 0:
		status.append("OVEREXPOSED")
	if not is_equal_approx(episode.spectacle_weight(contestant), 1.0):
		status.append("HITS COUNT x%s" % number(snappedf(episode.spectacle_weight(contestant), 0.01)))
	_status.text = "  ·  ".join(status) if contestant.is_alive() else ""
	modulate = Color(1, 1, 1, 1) if contestant.is_alive() else Color(0.55, 0.5, 0.6, 0.85)
	_show_solo(contestant, episode)


## The line under his monitor about his file: `fresh` when something new is
## in it (it shows in gold).
func show_file_note(text: String, fresh: bool) -> void:
	_file.text = text
	_file.visible = not text.is_empty()
	_file.add_theme_color_override("font_color", BroadcastTheme.GOLD if fresh else BroadcastTheme.MUTED)


## Shows a note instead of a contestant: a heading in `colour` and a few
## lines under it. The One-Man Show puts what's around him on the monitors
## nobody else needs.
func show_note(title: String, body: String, colour: Color = BroadcastTheme.GOLD) -> void:
	_contestant = null
	visible = true
	empty = false
	no_signal = false
	_box.visible = false
	_empty.visible = false
	_note_box.visible = true
	_note_title.text = title
	_note_title.add_theme_color_override("font_color", colour)
	_note_body.text = body
	tooltip_text = ""
	modulate = Color(1, 1, 1, 1)
	add_theme_stylebox_override("panel", _rim(false))


## The One-Man Show's lines: his trust where a grudge would be, his nerve
## under his health, and what he means to do this room. Hidden otherwise.
func _show_solo(contestant: Contestant, episode: Episode) -> void:
	_nerve_bar.visible = episode.solo
	_nerve.visible = episode.solo
	_file.visible = _file.visible and episode.solo
	_will.visible = episode.solo and contestant.is_alive()
	if not episode.solo:
		return
	_quirk.text = "TRUST %s%d  ·  %s" % ["+" if episode.his_trust > 0 else "", episode.his_trust, trust_word(episode.his_trust)]
	_quirk.add_theme_color_override("font_color", BroadcastTheme.SAFE if episode.his_trust > 0 else (BroadcastTheme.DANGER.lightened(0.2) if episode.his_trust < 0 else BroadcastTheme.MUTED))
	_perk.visible = false
	_nerve_bar.max_value = maxi(1, contestant.max_nerve)
	_nerve_bar.value = contestant.nerve
	var edge := episode.nerve_factor(contestant)
	_nerve.text = "NERVE %d / %d%s" % [contestant.nerve, contestant.max_nerve, "  ·  x%s ON THE EDGE" % number(edge) if edge > 1.0 else ""]
	if contestant.is_alive() and edge > 1.0:
		_outlook.text += "  ·  NERVE x%s" % number(edge)
	var will := episode.intent_view()
	_will.text = "▶ %s: %s" % [will["name"], will["text"]] if not will.is_empty() else ""
	_will.add_theme_color_override("font_color", BroadcastTheme.CYAN if int(will.get("trust_at_most", 0)) >= 0 else BroadcastTheme.MAGENTA.lightened(0.3))
	# The others' marks that mean nothing with one man.
	_status.text = _status.text.replace("OVEREXPOSED  ·  ", "").replace("  ·  OVEREXPOSED", "").replace("OVEREXPOSED", "")


## His trust in a word.
static func trust_word(trust: int) -> String:
	if trust <= -3:
		return "HOSTILE"
	if trust < 0:
		return "WARY OF YOU"
	if trust == 0:
		return "UNSURE OF YOU"
	if trust < 3:
		return "WARMING TO YOU"
	return "YOURS"


## Everything worth knowing about `contestant` right now, a line for each
## thing: who they are, their perk, and what each mark on their monitor
## means. It is the monitor's tooltip, and the control room shows it under
## the wall while the pointer is on the monitor.
static func about(contestant: Contestant, episode: Episode) -> String:
	var lines := PackedStringArray(["%s  ·  %s" % [contestant.display_name.to_upper(), contestant.quirk]])
	lines.append("%s.  %s" % [contestant.perk_name().to_upper(), Content.PERKS[contestant.perk]["text"]] if contestant.perk != "plain" else "No perk: they take hits as rolled.")
	if not contestant.gear.is_empty():
		lines.append("CARRIES: %s" % contestant.gear_text())
	if contestant.seasons > 0:
		lines.append("BACK AGAIN.  Got out of %d earlier season%s alive." % [contestant.seasons, "" if contestant.seasons == 1 else "s"])
	if not contestant.is_alive():
		return "\n".join(lines)
	if contestant.legend > 0:
		lines.append("LEGEND.  Survived %d hit%s that could well have killed them, so their hits count %d%% more for the rest of the season." % [contestant.legend, "" if contestant.legend == 1 else "s", roundi(Content.LEGEND_BONUS * contestant.legend * 100.0)])
	if contestant.fame > 0:
		lines.append("%s.  Survived %d episode%s, so their hits count %d%% more." % ["STAR" if contestant.is_star() else "KNOWN TO THE AUDIENCE", contestant.fame, "" if contestant.fame == 1 else "s", roundi(Content.FAME_BONUS * contestant.fame * 100.0)])
	if contestant == episode.closeup:
		lines.append("CLOSE-UP.  The cameras have picked them for this room: their hits count %d%% more here. It is someone else in the next." % roundi(Content.CLOSEUP_BONUS * 100.0))
	if contestant == episode.favourite:
		lines.append("AUDIENCE FAVOURITE.  Their hits count %d%% more, and their death costs the episode %d%% of its viewers." % [roundi(Content.FAVOURITE_BONUS * 100.0), roundi(Content.FAVOURITE_PENALTY * 100.0)])
	if contestant.defiance > 0:
		var tier := Content.defiance_tier(contestant.defiance)
		lines.append("%s (DEFIANCE %d).  A %d%% chance on entering each room that they %s." % [tier["name"], contestant.defiance, roundi(episode.act_chance(contestant) * 100.0), tier["text"]])
		if not contestant.plan.is_empty():
			lines.append("PLANNING TO %s on the way into the next room. Bring their defiance down below %d first and they'll think better of it." % [Content.ACT_WORDS[contestant.plan], Content.DEFIANCE_TO_ACT])
	if contestant.hits_here > 0:
		lines.append("OVEREXPOSED.  Hit %d time%s in this room: the audience has seen it, so their next hit here counts x%s. Hit someone else, or wait for the next room." % [contestant.hits_here, "" if contestant.hits_here == 1 else "s", number(snappedf(episode.exposure(contestant), 0.01))])
	if contestant.on_segment:
		lines.append("ON A SPONSOR SEGMENT.  A sponsor has borrowed them: nothing can be aimed at them in this room.")
	elif episode.segment_chance(contestant) > 0.0 and not episode.is_last_room():
		lines.append("A sponsor may borrow them for a segment: a %d%% chance on entering a room, and they can't be targeted there." % roundi(episode.segment_chance(contestant) * 100.0))
	if contestant.protected:
		lines.append("MUST SURVIVE.  The executive order is about them.")
	if contestant.running:
		lines.append("RUNNING.  Land a hit on them in this room or they leave the show alive.")
	if contestant.fainted:
		lines.append("OUT COLD.  Nothing can hit them for the rest of the room.")
	if contestant.shielded:
		lines.append("SHIELDED.  Another contestant will take their next hit: it does nothing.")
	if contestant.bleed > 0:
		lines.append("BLEEDING %d.  They take that much on entering each room. A heal stops it." % contestant.bleed)
	if contestant.wet:
		lines.append("WET.  Their next shock hit is doubled.")
	if episode.is_terrified(contestant):
		lines.append("TERRIFIED.  Hits on them roll only the lowest or the highest number.")
	if contestant.chill > 0:
		lines.append("CHILLED.  Their next hit deals %d more." % contestant.chill)
	return "\n".join(lines)


## Shows what `card_id` would do to this contestant. `selectable` lights the
## rim: the card is chosen and waiting for a target.
func show_preview(episode: Episode, card_id: String, selectable: bool) -> void:
	clear_preview()
	if _contestant == null or not _contestant.is_alive():
		return
	var data: Dictionary = Content.card(card_id)
	if selectable:
		add_theme_stylebox_override("panel", _rim(true))
	if str(data["target"]) == "none":
		return
	if _contestant.fainted:
		_set_preview("OUT COLD  ·  CAN'T BE REACHED", BroadcastTheme.MUTED)
		return
	if _contestant.on_segment:
		_set_preview("ON AN AD BREAK  ·  CAN'T BE TARGETED", BroadcastTheme.MUTED)
		return
	if no_signal:
		_set_preview("NO SIGNAL  ·  YOU'D BE ROLLING BLIND", BroadcastTheme.MUTED)
		return
	if data.has("stunt"):
		_set_preview("STUNT DOUBLE: THE NEXT KILLING HIT LEAVES THEM AT 1 HP" if not _contestant.lucky_save else "ALREADY HAS A STUNT DOUBLE", BroadcastTheme.CYAN if not _contestant.lucky_save else BroadcastTheme.MUTED)
		return
	if episode.solo and not data.has("min") and not data.has("heal_min") and not data.has("finish") and not data.has("half") and not data.has("coin"):
		_set_preview(solo_preview(episode, card_id, _contestant), BroadcastTheme.MAGENTA.lightened(0.35))
		return
	if data.has("heal_min"):
		_set_preview("HEALS %d-%d" % [int(data["heal_min"]), int(data["heal_max"])], BroadcastTheme.SAFE)
		return
	if data.has("spotlight"):
		var grudge := "  ·  DEFIANCE +%d" % int(data["rile"]) if data.has("rile") else ("  ·  DEFIANCE -%d" % mini(int(data["calm"]), _contestant.defiance) if data.has("calm") and _contestant.defiance > 0 else "")
		_set_preview("SPOTLIGHT: HITS COUNT +%d%%%s" % [roundi(float(data["spotlight"]) * 100.0), grudge], BroadcastTheme.GOLD)
		return
	if data.has("replay"):
		var again := _contestant.last_hit * float(data["replay"])
		_set_preview("REPLAY: +%s SPECTACLE" % number(snappedf(again, 0.1)) if again > 0.0 else "NO HIT TO REPLAY YET", BroadcastTheme.GOLD if again > 0.0 else BroadcastTheme.MUTED)
		return
	if data.has("rile"):
		_set_preview("DEFIANCE +%d%s" % [int(data["rile"]), "  ·  EVERYONE ELSE -%d" % int(data["cow"]) if data.has("cow") else ""], BroadcastTheme.MAGENTA.lightened(0.25))
		return
	if data.has("calm"):
		_set_preview("DEFIANCE -%d" % mini(int(data["calm"]), _contestant.defiance) if _contestant.defiance > 0 else "NO GRUDGE TO SETTLE", BroadcastTheme.SAFE if _contestant.defiance > 0 else BroadcastTheme.MUTED)
		return
	var damage := episode.damage_range(card_id, _contestant)
	if damage == Vector2i.ZERO:
		# A card that only leaves a status behind.
		var effects := PackedStringArray()
		if data.has("bleed"):
			effects.append("BLEEDS %d A ROOM" % int(data["bleed"]))
		if data.has("wet"):
			effects.append("GETS WET")
		if data.has("fear"):
			effects.append("TERRIFIED THIS ROOM")
		if data.has("closeup"):
			effects.append("THE CLOSE-UP MOVES HERE" if episode.closeup != _contestant else "ALREADY IN CLOSE-UP")
		# Or a card that needs something they haven't got.
		var nothing := "NO EFFECT"
		if data.has("finish"):
			nothing = "NEEDS %d HP OR LESS" % int(data["finish"]) if _contestant.hp > 1 else "ALREADY AT 1 HP"
		elif data.has("per_bleed"):
			nothing = "NOT BLEEDING: NOTHING HAPPENS"
		_set_preview("  ·  ".join(effects) if not effects.is_empty() else nothing, BroadcastTheme.CYAN if not effects.is_empty() else BroadcastTheme.MUTED)
		return
	var takes := "TAKES %d-%d" % [damage.x, damage.y] if damage.x != damage.y else "TAKES %d" % damage.x
	if damage.x != damage.y and (data.has("extremes") or episode.is_terrified(_contestant)):
		takes = "TAKES %d OR %d" % [damage.x, damage.y]
	if data.has("coin"):
		takes = "50%%: TAKES %d" % damage.y
	if data.has("brink"):
		takes = "%d%%: LEFT AT 1 HP" % roundi(float(data["brink"]) * 100.0)
	var risk := episode.kill_chance(card_id, _contestant)
	# The second line is the answer to "why this card, on them?": what the
	# hit would add to (or take from) tonight's viewers.
	var worth := worth_text(episode.hit_worth(card_id, _contestant))
	if _contestant.shielded:
		_set_preview("SHIELDED  ·  THIS HIT IS BLOCKED", BroadcastTheme.CYAN)
	elif risk >= 0.999:
		_set_preview("%s  ·  WILL DIE\n%s" % [takes, worth], BroadcastTheme.DANGER)
	elif risk > 0.0:
		var gasp := "GASP +%d%%" % roundi(episode.gasp_chance(card_id, _contestant) * episode.gasp_rate() * 100.0) if episode.gasp_rate() > 0.0 else "NO GASPS"
		_set_preview("%s  ·  %d%% KILL CHANCE\n%s  ·  %s" % [takes, roundi(risk * 100.0), worth, gasp], BroadcastTheme.DANGER.lightened(0.2))
	elif damage.y >= _contestant.hp:
		_set_preview("%s  ·  INSURED, LEFT AT 1 OR MORE\n%s" % [takes, worth], BroadcastTheme.GOLD)
	else:
		var left := "LEFT AT %d-%d" % [_contestant.hp - damage.y, _contestant.hp - damage.x] if damage.x != damage.y else "LEFT AT %d" % (_contestant.hp - damage.x)
		_set_preview("%s  ·  %s\n%s" % [takes, left, worth], BroadcastTheme.SAFE)


## What one of the One-Man Show's cards would do to him, in two short
## lines: his nerve (and the chance he panics), his trust, his mind.
static func solo_preview(episode: Episode, card_id: String, man: Contestant) -> String:
	var data := Content.card(card_id)
	var first := PackedStringArray()
	var second := PackedStringArray()
	if data.has("fright_min"):
		var low := episode.fright_amount(int(data["fright_min"]))
		var high := episode.fright_amount(int(data["fright_max"]))
		first.append("NERVE -%d" % low if low == high else "NERVE -%d-%d" % [low, high])
		var panic := episode.panic_chance(card_id, man)
		if panic > 0.0:
			first.append("%d%% HIS BREAKING POINT" % roundi(panic * 100.0))
			second.append("THEN %d%% HE RISES, %d%% HE BREAKS" % [roundi(episode.rise_chance() * 100.0), 100 - roundi(episode.rise_chance() * 100.0)])
		else:
			first.append("LEFT AT %d" % (man.nerve - high) if low == high else "LEFT AT %d-%d" % [man.nerve - high, man.nerve - low])
	if data.has("settle"):
		first.append("NERVE +%d" % mini(int(data["settle"]), man.max_nerve - man.nerve))
	for key: String in ["laughs", "heart"]:
		if data.has(key):
			first.append("+%s SPECTACLE" % number(snappedf(float(data[key]) * episode.spectacle_weight(man), 0.1)))
	if data.has("spotlight"):
		first.append("HE COUNTS +%d%% THIS ROOM" % roundi(float(data["spotlight"]) * 100.0))
	if data.has("will"):
		second.append("HE'LL BE %s" % str(Content.Solo.INTENTS[str(data["will"])]["name"]))
	if data.has("his_trust"):
		second.append("TRUST %s%d" % ["+" if int(data["his_trust"]) > 0 else "", int(data["his_trust"])])
	if data.has("fear"):
		second.append("TERRIFIED THIS ROOM")
	if data.has("wet"):
		second.append("GETS WET")
	return "  ·  ".join(first) + ("\n" + "  ·  ".join(second) if not second.is_empty() else "")


## What a hit is worth in viewers, for the preview: "WORTH +12K", or a range
## when the roll decides ("WORTH -4K TO +70K").
static func worth_text(worth: Vector2i) -> String:
	if worth.x == worth.y:
		return "WORTH %s VIEWERS" % _signed(worth.x)
	return "WORTH %s TO %s" % [_signed(worth.x), _signed(worth.y)]


static func _signed(viewers: int) -> String:
	return ("+" if viewers >= 0 else "-") + LiveBadge.short_count(absi(viewers))


## The monitor's frame: cyan while a card is waiting for a target, gold
## while the orientation points at it.
func _rim(selectable: bool) -> StyleBoxFlat:
	var style := BroadcastTheme.panel_style(12)
	if coached:
		style.border_color = BroadcastTheme.GOLD
		style.set_border_width_all(4)
	elif selectable:
		style.border_color = BroadcastTheme.CYAN
	return style


## A card is being aimed (or not): the description of the contestant hides
## while it is, so the preview is all there is to read.
func set_aiming(on: bool) -> void:
	aiming = on
	tooltip_text = "" if on or _contestant == null else _about_text


func clear_preview() -> void:
	_preview.text = ""
	add_theme_stylebox_override("panel", _rim(false))


## Pops `text` over the monitor and fades it out.
func flash(text: String, color: Color) -> void:
	_flash.text = text
	_flash.add_theme_color_override("font_color", color)
	_flash.modulate.a = 1.0
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_tween = _flash.create_tween()
	_flash_tween.tween_interval(0.8)
	_flash_tween.tween_property(_flash, "modulate:a", 0.0, 0.6)


## 3.0 -> "3", 1.5 -> "1.5"
static func number(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value


func _set_bar(value: float) -> void:
	_bar.value = value
	_fill.bg_color = BroadcastTheme.SAFE.lerp(BroadcastTheme.DANGER, 1.0 - value / maxf(1.0, _bar.max_value))


func _set_preview(text: String, color: Color) -> void:
	_preview.text = text
	_preview.add_theme_color_override("font_color", color)


func _label(parent: Control, font_size: int, color: Color, headline := false) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if headline:
		BroadcastTheme.headline(label, font_size, color, Color(0, 0, 0, 0.6))
	else:
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
