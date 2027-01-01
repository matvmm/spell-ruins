# -- Player.gd -- #
extends Node
class_name Player

var texture: Texture = preload("res://sprites/entities/player/player1.png")
var isDead: bool = false
var isCasting: bool = false
var isCastingAnimation: bool = false
var reloaded: bool = true
var reloadingTime: int = Global.player["spellReloadingTime"]
var possibleCastingTiles: Array = []
var lastCastSpellDir: Dictionary = {"x": 0, "y": 0}
var lastCastSpellPos: Dictionary = {"x": 0, "y": 0}
var lastCastSpellTarget: Dictionary = {}
var type: String = "player"
var id: int

var movement_script = preload("res://scripts/entities/movement.gd")

onready var main: Node2D = get_parent()
onready var mv: Node2D = get_node_or_null("mv")
onready var s: Sprite
onready var selects: Sprite
onready var tween: Tween


func _ready():
	create_movement()
	create_tween()
	
	create_self_sprite()
	draw_self()
	
	Global.connect("playerAttack", self, "spell_cast_select")
	Global.connect("playerDamage", self, "_on_player_damage")

func _input(event):
	if isDead: return
	if main.canvaslayer.info_window.visible: return
	if main.canvaslayer.change_module_menu.visible: return
	if !Global.playerTurn || isCastingAnimation: return
	
#	if Input.is_action_just_pressed("UP"):    move( 0, -1)
#	if Input.is_action_just_pressed("DOWN"):  move( 0, +1)
#	if Input.is_action_just_pressed("LEFT"):  move(-1,  0)
#	if Input.is_action_just_pressed("RIGHT"): move(+1,  0)
	
	if !isCasting:
		if Input.is_action_just_pressed("LEFT"):  move(-1,  0)
		if Input.is_action_just_pressed("RIGHT"): move( 1,  0)
		if Input.is_action_just_pressed("UP"):    move( 0, -1)
		if Input.is_action_just_pressed("DOWN"):  move( 0,  1)
	
	if Input.is_action_just_pressed("CAST_SPELL"):
		yield(get_tree(), "idle_frame")
		spell_cast_select()
	
	if event is InputEventMouse:
		var gridClick = {
			"x": int(main.camera.get_global_mouse_position().x/Global.TILESIZE),
			"y": int(main.camera.get_global_mouse_position().y/Global.TILESIZE),
		}
		
		draw_selected_tile(gridClick)
		
		if event is InputEventMouseButton && event.pressed:
			if main.canvaslayer.inspecting:
				main.inspect(gridClick)
				return
			
			if isCasting:
				for i in possibleCastingTiles:
					if gridClick["x"] == i["x"] && gridClick["y"] == i["y"]:
						cast_spell(i)
			else:
				
				var pos = main.map["entities"][0]["pos"]
				var dx = abs(gridClick["x"] - pos["x"])
				var dy = abs(gridClick["y"] - pos["y"])
				
				if (dx <= 1 && dy <= 1) && !(dx == 0 && dy == 0):
					if gridClick["x"] == pos["x"]-1 && gridClick["y"] == pos["y"]-1: move(-1, -1) # right-up
					elif gridClick["x"] == pos["x"]-1 && gridClick["y"] == pos["y"]+1: move(-1, +1) # right-down
					elif gridClick["x"] == pos["x"]+1 && gridClick["y"] == pos["y"]-1: move(+1, -1) # left-up
					elif gridClick["x"] == pos["x"]+1 && gridClick["y"] == pos["y"]+1: move(+1, +1) # left-down
					
					elif gridClick["x"] == pos["x"]-1: move(-1,  0) # left
					elif gridClick["x"] == pos["x"]+1: move(+1,  0) # right
					elif gridClick["y"] == pos["y"]-1: move( 0, -1) # up
					elif gridClick["y"] == pos["y"]+1: move( 0, +1) # down
					
					reloadingTime -= 1
					check_reloading()


# logic
func create_movement():
	var nmv: Node2D = Node2D.new()
	nmv.set_script(movement_script)
	nmv.name = "mv"
	add_child(nmv)
	mv = nmv

func move(x: int ,y: int):
	if !Global.playerTurn: return
	
	if !main.interact_with_object_by_pos({"x": main.map["entities"][0]["pos"]["x"]+x, "y": main.map["entities"][0]["pos"]["y"]+y}):
		mv.move_self(x, y)
	
	main.pick_item(main.find_entity_by_id(id)["pos"])
	
	Global.player_moved()
	draw_self()
	
	isCasting = false
	remove_spell_cast_tiles()

func apply_staff_effects():
	var stats = {
		"spellDistance": Global.player["spellDistance"],
		"spellDamage": Global.player["spellDamage"],
		"spellReloadingTime": Global.player["spellReloadingTime"],
	}
	
	for i in ["top", "handle", "bottom", "extra"]:
		if Global.modules[i][Global.player["modules"][i]] == null: continue
		var module = Global.modules[i][Global.player["modules"][i]]
		
		for o in module["effects"]:
			match o:
				"effectDistance":
					stats["spellDistance"] += module["effects"][o]
				"effectDamage":
					stats["spellDamage"] += module["effects"][o]
				"effectReloadingTime":
					stats["spellReloadingTime"] += module["effects"][o]
	
	return stats

func spell_cast_select():
	if isDead: return
	if !Global.playerTurn: return
	if !reloaded: return
	
	isCasting = not isCasting
	if !isCasting:
		remove_spell_cast_tiles()
		return
	
	possibleCastingTiles.clear()
	
	var pos = main.map["entities"][0]["pos"]
	var stats = apply_staff_effects()
	
	for d in [{"x": -1, "y": 0}, {"x": 1, "y": 0}, {"x": 0, "y": -1}, {"x": 0, "y": 1}]:
		for i in stats["spellDistance"]:
			var cell = {"x": pos["x"] + d.x * (i + 1), "y": pos["y"] + d.y * (i + 1)}
			if mv.check_collisions(cell):
				possibleCastingTiles.append(cell)
				break
			if i == stats["spellDistance"] - 1: possibleCastingTiles.append(cell)
	
	draw_spell_recoil_tiles(get_recoil_tiles())
	yield(get_tree(), "idle_frame")
	draw_spell_cast_tiles(possibleCastingTiles)

func get_recoil_distance():
	var distance = 0
	for i in ["top", "handle", "bottom", "extra"]:
		for o in Global.modules[i][Global.player["modules"][i]]["actions"]:
			if o["type"] == "recoil": distance += o.get("distance", 1)
	return distance

func get_recoil_tiles():
	var result = []
	for target in possibleCastingTiles:
		var cell = main.map["entities"][0]["pos"]
		for i in get_recoil_distance():
			var next = {
				"x": cell["x"] - int(sign(target["x"] - main.map["entities"][0]["pos"]["x"])),
				"y": cell["y"] - int(sign(target["y"] - main.map["entities"][0]["pos"]["y"])),
			}
			if mv.check_collisions(next, id): break
			cell = next
		if cell != main.map["entities"][0]["pos"]: result.append(cell)
	return result

func cast_spell(pos: Dictionary):
	isCasting = false
	isCastingAnimation = true
	remove_spell_cast_tiles()
	
	lastCastSpellDir["x"] = 0
	lastCastSpellDir["y"] = 0
	var ppos: Dictionary = main.map["entities"][0]["pos"]
	lastCastSpellDir["x"] = -1 if pos["x"] < ppos["x"] else 1
	if pos["x"] == ppos["x"]: lastCastSpellDir["x"] = 0
	lastCastSpellDir["y"] = -1 if pos["y"] < ppos["y"] else 1
	if pos["y"] == ppos["y"]: lastCastSpellDir["y"] = 0
	
	var t: float = draw_cast_spell(pos)
	yield(get_tree().create_timer(t), "timeout")
	
	var stats: Dictionary = apply_staff_effects()
	
	lastCastSpellPos = pos.duplicate()
	lastCastSpellTarget = entity_at(pos)
	var me = main.find_entity_by_id(id)["pos"]
	var length = int(abs(pos["x"] - me["x"]) + abs(pos["y"] - me["y"]))
	for i in range(length, length + 1):
		hit_cell({"x": me["x"] + lastCastSpellDir["x"] * i, "y": me["y"] + lastCastSpellDir["y"] * i}, stats["spellDamage"])
	
	apply_staff_effects()
	apply_cast_actions()
	remove_drawing_cast_spell()
	isCastingAnimation = false
	reloaded = false
	reloadingTime = stats["spellReloadingTime"]
	Global.emit_signal("playerReloading")
	Global.player_moved()

func hit_cell(pos: Dictionary, damage: int):
	var target = entity_at(pos)
	if !target.empty(): target["node"].change_health(-damage)
	if main.map["map"][main.from_xy_to_index(pos["x"], pos["y"])] == "b":
		main.destroy_object_on_map(pos)

func entity_at(pos: Dictionary):
	for i in main.map["entities"]:
		if i["id"] != id && i["pos"]["x"] == pos["x"] && i["pos"]["y"] == pos["y"]:
			return i
	return {}

func apply_cast_actions():
	for i in ["top", "extra", "handle", "bottom"]:
		if Global.player["modules"][i] == null: continue
		var module = Global.modules[i][Global.player["modules"][i]]
		if module == null: continue
		
		if !module.has("actions"): continue
		
		for o in module["actions"]:
			var handler_name = Global.actionTranslate.get(o["type"])
			if handler_name:
				call(handler_name, o)

func check_reloading():
	if reloadingTime <= 0:
		reloaded = true
		Global.emit_signal("playerReloaded")

func die():
	isDead = true
	isCasting = false
	remove_spell_cast_tiles()
	draw_die()
	main.canvaslayer.game_over_screen.show()



# actions
# logic
func has_action(action: String) -> bool:
	for i in ["top", "handle", "bottom", "extra"]:
		for o in Global.modules[i][Global.player["modules"][i]]["actions"]:
			if o["type"] == action: return true
	return false

func move_enemy(enemy: Dictionary, pos: Dictionary):
	enemy["pos"] = pos
	enemy["node"].draw_self()
	enemy["node"].draw_danger_tiles()

func apply_recoil(action: Dictionary):
	var distance: int = 1
	if "distance" in action:
		distance = action["distance"]
	
	var dirX: int = int(sign(-lastCastSpellDir["x"]))
	var dirY: int = int(sign(-lastCastSpellDir["y"]))
	
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var bpos: Dictionary = entity["pos"]
	for i in distance:
		var pos: Dictionary = entity["pos"]
		var nextPOS: Dictionary = {"x": pos["x"] + dirX, "y": pos["y"] + dirY}
		
		if mv.check_collisions(nextPOS, id):
			if main.map["map"][main.from_xy_to_index(nextPOS["x"], nextPOS["y"])] == "c":
				main.interact_with_object_by_pos(nextPOS)
			break
		
		entity["pos"] = nextPOS
		main.pick_item(nextPOS)
		
		if main.map["map"][main.from_xy_to_index(nextPOS["x"], nextPOS["y"])] == "oD":
			break
	
	main.interact_with_object_by_pos(entity["pos"])
	
	if dirX != 0 && has_node("s") && get_node("s") is Sprite:
		get_node("s").flip_h = dirX < 0
	
	draw_self()
	draw_recoil(bpos)

func apply_blast(_action: Dictionary):
	var damage = apply_staff_effects()["spellDamage"]
	var hurt = false
	for i in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var cell = {"x": int(lastCastSpellPos["x"] + i.x), "y": int(lastCastSpellPos["y"] + i.y)}
		var me = main.find_entity_by_id(id)["pos"]
		if cell["x"] == me["x"] && cell["y"] == me["y"]: hurt = true
		else: hit_cell(cell, damage)
	if hurt:
		Global.player["health"] -= 1
		Global.emit_signal("playerDamage")
	
	draw_blast(lastCastSpellPos)

func apply_push(action: Dictionary):
	var distance: int = 1
	if "distance" in action:
		distance = action["distance"]
	
	if lastCastSpellTarget.empty() || main.find_entity_by_id(lastCastSpellTarget["id"]) == null: return
	var next = {"x": lastCastSpellTarget["pos"]["x"] + lastCastSpellDir["x"]*distance, "y": lastCastSpellTarget["pos"]["y"] + lastCastSpellDir["y"]*distance}
	
	if !mv.check_collisions(next, lastCastSpellTarget["id"]):
		move_enemy(lastCastSpellTarget, next)
		lastCastSpellTarget["node"].stunned = true
		draw_recoil(lastCastSpellTarget["pos"])

func apply_swap(_action: Dictionary):
	if lastCastSpellTarget.empty(): return
	var me = main.find_entity_by_id(id)
	if main.find_entity_by_id(lastCastSpellTarget["id"]) == null:
		me["pos"] = lastCastSpellPos.duplicate()
	else:
		var old = me["pos"]
		me["pos"] = lastCastSpellTarget["pos"]
		move_enemy(lastCastSpellTarget, old)
	main.pick_item(me["pos"])
	draw_self()

# drawing
func draw_blast(pos: Dictionary):
	var allbs: Node2D = Node2D.new()
	allbs.name = "allbs"
	add_child(allbs)
	
	var bst: Texture = load("res://sprites/other/blast1.png")
	
	for i in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var bs: Sprite = Sprite.new()
		
		bs.texture = bst
		bs.z_index = 4
		bs.modulate.a = 0.0
		bs.position = Vector2(
			(pos["x"]+i.x)*Global.TILESIZE+Global.TILESIZE/2,
			(pos["y"]+i.y)*Global.TILESIZE+Global.TILESIZE/2
		)
		
		allbs.add_child(bs)
		
		tween.interpolate_property(bs, "modulate:a", 0.0, 1.0, 0.2)
		tween.interpolate_property(bs, "modulate:a", 1.0, 0.0, 0.8, Tween.TRANS_LINEAR, Tween.EASE_IN, 0.2)
		tween.interpolate_property(bs, "scale", Vector2.ONE, Vector2.ONE*2, 0.8, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(bs, "rotation", 0.0, rand_range(-0.5, 0.5), 1.0)
		tween.start()
	
	main.camera.shake(1.0, 1.0)
	yield(get_tree().create_timer(1.0), "timeout")
	remove_child(allbs)
	allbs.queue_free()

func apply_stun(action: Dictionary):
	if lastCastSpellTarget.empty(): return
	if main.find_entity_by_id(lastCastSpellTarget["id"]) == null: return
	
	var turns: int = 1
	if "turns" in action:
		turns = action["turns"]
	
	lastCastSpellTarget["node"].stunnedTurns = turns

func draw_recoil(pos: Dictionary):
	var cr: Sprite = Sprite.new()
	cr.texture = load("res://sprites/other/circle1.png")
	cr.position = Vector2(pos["x"], pos["y"])*Global.TILESIZE + Vector2.ONE*int(Global.TILESIZE/2)
	cr.modulate.a = 0.0
	cr.scale = Vector2.ZERO
	add_child(cr)
	
	tween.interpolate_property(cr, "scale", Vector2.ZERO, Vector2.ONE*2, 0.8, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(cr, "modulate:a", 0.0, 1.0, 0.2)
	tween.interpolate_property(cr, "modulate:a", 1.0, 0.0, 0.6, 0.2)
	tween.start()
	
	get_tree().create_timer(0.9).connect("timeout", cr, "queue_free")



# drawing
func draw_selected_tile(pos: Dictionary):
	if !selects:
		var nselects: Sprite = Sprite.new()
		nselects.name = "selects"
		nselects.centered = false
		nselects.texture = load("res://sprites/other/move_tiles1.png")
		nselects.z_index = 2
		nselects.modulate.a = 0.1
		main.add_child(nselects)
		selects = nselects
	
	selects.position = Vector2(pos["x"]*Global.TILESIZE, pos["y"]*Global.TILESIZE)

func _on_player_damage():
	if isDead: return
	if Global.player["health"] <= 0: die()
	
	var strength = lerp(2.5, 0.75, clamp(float(Global.player["health"]) / Global.player["maxhealth"], 0.0, 1.0))
	if main.camera: main.camera.shake(strength, strength*0.1)
	
	tween.interpolate_property(s, "modulate:a", 0.2, 1.0, 0.2)
	tween.interpolate_property(s, "rotation", 0.5, 0.0, 0.2, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()

func draw_die():
	var pos: Dictionary = main.map["entities"][0]["pos"]
	
	s.hide()
	var sgrave: Sprite = Sprite.new()
	sgrave.texture = load("res://sprites/entities/grave1.png")
	sgrave.centered = false
	sgrave.position = Vector2(pos["x"]*Global.TILESIZE, pos["y"]*Global.TILESIZE)
	main.add_child(sgrave)
	
	if main.camera: main.camera.shake(1.0, 1.5)

func draw_cast_spell(pos: Dictionary):
	var cs: Sprite = Sprite.new()
	
	cs.texture = load("res://sprites/spells/spell1.png")
	cs.z_index = 2
	cs.centered = true
	cs.name = "cs"
	cs.position = Vector2(main.map["entities"][0]["pos"]["x"],main.map["entities"][0]["pos"]["y"])*Global.TILESIZE + Vector2.ONE*Global.TILESIZE/2
	
	add_child(cs)
	
	tween.interpolate_property(cs, "modulate:a", 0.0, 1.0, 0.2)
	var speedT = cs.position.distance_to(Vector2(pos["x"],pos["y"])*Global.TILESIZE)*0.005
	tween.interpolate_property(cs, "position", cs.position, Vector2(pos["x"], pos["y"])*Global.TILESIZE + Vector2.ONE*Global.TILESIZE/2, speedT, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.start()
	
	return speedT

func remove_drawing_cast_spell():
	if !has_node("cs"): return
	
	tween.interpolate_property(get_node("cs"), "modulate:a", 1.0, 0.0, 0.1)
	tween.interpolate_property(get_node("cs"), "scale", get_node("cs").scale, get_node("cs").scale*2.0, 0.1)
	tween.start()
	
	yield(get_tree().create_timer(0.1), "timeout")
	get_node("cs").queue_free()

func draw_spell_cast_tiles(positions: Array):
	if !has_node("scts"):
		var n: Node2D = Node2D.new()
		n.name = "scts"
		main.add_child(n)
	var n = main.get_node("scts")
	
	var txtr: Texture = load("res://sprites/other/spell_cast_tiles1.png")
	for i in positions:
		var sct: Sprite = Sprite.new()
		
		sct.texture = txtr
		sct.z_index = 1
		sct.centered = true
		sct.position = Vector2(i["x"]*Global.TILESIZE+Global.TILESIZE/2, i["y"]*Global.TILESIZE+Global.TILESIZE/2)
		
		n.add_child(sct)
		
		tween.interpolate_property(sct, "modulate:a", 0.0, 1.0, 0.2, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sct, "scale", Vector2.ONE*1.5, Vector2.ONE, 0.1, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.start()

func draw_spell_recoil_tiles(positions: Array):
	if !has_node("scts"):
		var n: Node2D = Node2D.new()
		n.name = "scts"
		main.add_child(n)
	var n = main.get_node("scts")
	
	var txtr: Texture = load("res://sprites/other/spell_cast_tiles2.png")
	for i in positions:
		var sct: Sprite = Sprite.new()
		
		sct.texture = txtr
		sct.z_index = 1
		sct.centered = true
		sct.position = Vector2(i["x"]*Global.TILESIZE+Global.TILESIZE/2, i["y"]*Global.TILESIZE+Global.TILESIZE/2)
		sct.modulate = Color(0.5, 0.5, 0.5, 0.0)
		
		n.add_child(sct)
		
		tween.interpolate_property(sct, "modulate:a", 0.0, 1.0, 0.2, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sct, "scale", Vector2.ONE*1.5, Vector2.ONE, 0.1, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.start()

func remove_spell_cast_tiles():
	if !main.has_node("scts"): return
	
	tween.interpolate_property(main.get_node("scts"), "modulate:a", 1.0, 0.0, 0.1, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	yield(get_tree().create_timer(0.1), "timeout")
	
	if main.has_node("scts"): main.get_node("scts").queue_free()

func draw_self():
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var pos = entity["pos"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	tween.interpolate_property(s, "position", s.position, Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE)-s.offset, 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func create_self_sprite():
	if get_node_or_null("s"): return
	
	var nS: Sprite = Sprite.new()
	
	nS.texture = texture
	nS.centered = false
	nS.offset = Vector2(-8, -16)
	nS.z_index = 1
	nS.scale = nS.texture.get_size() / (Vector2.ONE*Global.TILESIZE)
	
	add_child(nS)
	s = nS
	s.name = "s"
	
	draw_idle_animation()

func draw_idle_animation():
	var t: Tween = Tween.new()
	add_child(t)
	t.interpolate_property(s, "scale", Vector2(0.90, 1.00), Vector2(1.00, 0.90), 1.5, Tween.TRANS_CIRC, Tween.EASE_IN_OUT)
	t.interpolate_property(s, "scale", Vector2(1.00, 0.90), Vector2(0.90, 1.00), 1.5, Tween.TRANS_CIRC, Tween.EASE_IN_OUT, 0.8)
	t.repeat = true
	t.start()

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
