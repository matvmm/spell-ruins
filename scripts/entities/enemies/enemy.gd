# -- Enemy.gd -- #
extends Node
class_name Enemy

var texture: Texture = preload("res://sprites/tilesets/nulltile.png")
var type: String
var id: int
var speed: int = 1
var health: int = 0
var damage: int = 0
var stunned: bool = false
var stunnedTurns: int = 0

# multipleAttack
var nowAttack: int = 0

# spawnEntity
var nowSpawnRate: int = 0
var nowSpawnPos: int = 0

var movement_script = preload("res://scripts/entities/movement.gd")

onready var main: Node2D = get_parent()
onready var mv: Node2D = get_node_or_null("mv")
onready var s: Sprite
onready var tween: Tween


func _ready():
	create_movement()
	create_tween()
	
	create_self_sprite()
	draw_self()
	draw_danger_tiles()
	
	Global.connect("playerMoved", self, "make_move")


# logic
func create_movement():
	var nmv: Node2D = Node2D.new()
	nmv.set_script(movement_script)
	nmv.name = "mv"
	nmv.speed = speed
	add_child(nmv)
	mv = nmv

func make_move():
	if Global.playerTurn || !main.find_entity_by_id(0) || !main.find_entity_by_id(id): return
	if stunnedTurns > 0:
		stunned = true
		s.modulate = Color(0.5, 0.5, 0.5, 1.0)
		stunnedTurns -= 1
		Global.enemy_moved()
		return
	if stunned:
		stunned = false
		s.modulate = Color.white
		Global.enemy_moved()
		return
	
	var dx = main.find_entity_by_id(0)["pos"]["x"] - main.find_entity_by_id(id)["pos"]["x"]
	var dy = main.find_entity_by_id(0)["pos"]["y"] - main.find_entity_by_id(id)["pos"]["y"]
	
	if can_attack(dx, dy):
		attack(dx, dy)
	else:
		step_to_attack(dx, dy)
		draw_danger_tiles()
	
	if Global.entityTranslate[type].has("multipleAttacks"):
		nowAttack = (nowAttack + 1) % Global.entityTranslate[type]["attacks"].size()
		draw_danger_tiles()
	
	var didSpawn: bool = false
	if Global.entityTranslate[type].has("spawnEntityRate"):
		nowSpawnRate = (nowSpawnRate + 1) % Global.entityTranslate[type]["spawnEntityRate"]
	if Global.entityTranslate[type].has("spawnEntityType") && Global.entityTranslate[type].has("spawnEntityType"):
		if nowSpawnRate == 0:
			spawn_entity(Global.entityTranslate[type]["spawnEntityType"], Global.entityTranslate[type]["spawnEntityPos"])
			didSpawn = true
	if Global.entityTranslate[type].get("dieAfterSpawn", false) && didSpawn:
		Global.enemy_moved()
		die()
		return
	
	Global.enemy_moved()

func step_to_attack(dx, dy):
	var bx = dx
	var by = dy
	for i in current_attacks():
		if max(abs(dx - i.x), abs(dy - i.y)) < max(abs(bx), abs(by)):
			bx = dx - i.x
			by = dy - i.y
	mv.move_self(int(sign(bx)), int(sign(by)))
	draw_self()

func attack(dx, dy):
	for axis in [["position:x", s.position.x, sign(dx)], ["position:y", s.position.y, sign(dy)]]:
		var to = axis[1] + axis[2] * Global.TILESIZE * 0.5
		tween.interpolate_property(s, axis[0], axis[1], to, 0.1, Tween.TRANS_LINEAR)
		tween.interpolate_property(s, axis[0], to, axis[1], 0.15, Tween.TRANS_CIRC, Tween.EASE_OUT, 0.1)
	tween.start()
	
	Global.player["health"] -= damage
	Global.emit_signal("playerDamage")

func current_attacks():
	var data: Dictionary = Global.entityTranslate[type]
	if data.has("multipleAttacks"):
		return data["attacks"][nowAttack]
	return data["attacks"]

func can_attack(dx, dy):
	for i in current_attacks():
		if i["x"] == dx && i["y"] == dy:
			return true
	return false

func spawn_entity(type: String, positions: Array):
	var pos: Dictionary  = main.find_entity_by_id(id)["pos"]
	var poss: Dictionary = positions[nowSpawnPos]
	var newID: int = 0; for e in main.map["entities"]: newID = int(max(newID, e["id"] + 1))
	var e: Dictionary = {
		"id": newID,
		"type": type,
		"pos": {
			"x": pos["x"]+poss["x"],
			"y": pos["y"]+poss["y"]
		}
	}
	
	main.map["entities"].append(e)
	main.create_entity(e)
	
	nowSpawnPos = (nowSpawnPos + 1) % positions.size()

func change_health(change: int):
	health += change
	
	if main.camera: main.camera.shake(abs(change)*0.5, 0.15)
	
	tween.interpolate_property(s, "modulate:a", 0.2, 1.0, 0.2)
	tween.interpolate_property(s, "rotation", 0.5, 0.0, 0.2, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	if health <= 0: die()

func die():
	var isboss: bool = Global.entityTranslate[type].has("boss")
	
	randomize()
	var random: int = randi()%6
	if random == 0 && !isboss: drop_item("heal")
	
	var givegold: int = 1 + randi() % int(max(1, int(Global.level / 10.0 * (2.0 if isboss else 1.0)) + 1))
	Global.player["gold"] += givegold
	Global.emit_signal("playerGold")
	
	if isboss:
		var pos: Dictionary = main.find_entity_by_id(id)["pos"]
		var h: Dictionary = {
			"id": main.map["items"].size(),
			"type": "godcrystal",
			"pos": {
				"x": pos["x"],
				"y": pos["y"]
			}
		}
		main.map["items"].append(h)
		main.create_item(h)
	
	for i in main.map["entities"].size():
		if main.map["entities"][i]["id"] == id:
			main.map["entities"].remove(i)
			break
	
	yield(get_tree().create_timer(draw_die()), "timeout")
	
	Global.disconnect("playerMoved", self, "make_move")
	queue_free()

func drop_item(itemTYPE: String):
	var itemID: int = main.map["items"].size()
	var itemPOS = main.find_entity_by_id(id)["pos"].duplicate()
	var item = {"id": itemID, "type": itemTYPE, "pos": itemPOS}
	
	main.map["items"].append(item)
	main.create_item(item)



# drawing
func draw_danger_tiles():
	remove_danger_tiles()
	
	var dangerTileTexture: Texture = load("res://sprites/other/dangertile2.png")
	
	var dts: Node2D = Node2D.new()
	dts.name = "dts"
	add_child(dts)
	
	for i in current_attacks():
		var pos: Dictionary = main.find_entity_by_id(id)["pos"]
		var dtpos: Dictionary = {"x": pos["x"] + i["x"], "y": pos["y"] + i["y"]}
		
		if dtpos["x"] < 0 || dtpos["y"] < 0 || dtpos["x"] >= main.map["sx"] || dtpos["y"] >= main.map["sy"]: continue
		if Global.mapCollision[main.map["map"][main.from_xy_to_index(dtpos["x"], dtpos["y"])]]: continue
		
		var dt: Sprite = Sprite.new()
		
		dt.texture = dangerTileTexture
		dt.centered = false
		dt.position = Vector2(dtpos["x"]*Global.TILESIZE, dtpos["y"]*Global.TILESIZE)
		dt.modulate.a = 0.0
		
		dts.add_child(dt)
		
		tween.interpolate_property(dt, "modulate:a", 0.0, 0.3, 0.2)
		tween.start()

func remove_danger_tiles():
	if !has_node("dts"): return
	
	var n = get_node("dts")
	n.name = "dts_old"
	
	tween.interpolate_property(n, "modulate:a", n.modulate.a, 0.0, 0.1)
	tween.interpolate_callback(n, 0.2, "queue_free")
	tween.start()
	
	remove_child(n)
	n.queue_free()

func draw_die():
	var time: float = 0.2
	randomize()
	var randomPOS: Vector2 = Vector2(rand_range(-64.0, 32.0), rand_range(-64.0, 32.0))
	var randomROT: float = rand_range(-0.5, 0.5)
	tween.interpolate_property(s, "scale", s.scale, s.scale+Vector2.ONE*1.5, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.interpolate_property(s, "modulate:a", s.modulate.a, 0.0, time)
	tween.interpolate_property(s, "position", s.position, s.position+randomPOS, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.interpolate_property(s, "rotation", s.rotation, randomROT, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.start()
	
	remove_danger_tiles()
	
	return time

func draw_self():
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var pos = entity["pos"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	tween.interpolate_property(s, "position", s.position, Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE)-s.offset, 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func create_self_sprite():
	if get_node_or_null("s"): return
	
	var pos = main.find_entity_by_id(id)["pos"]
	var nS: Sprite = Sprite.new()
	
	nS.texture = texture
	nS.centered = false
	nS.offset = Vector2(-8, -16)
	nS.position = Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE)-nS.offset
	nS.z_index = 1
	nS.modulate.a = 0.0
	nS.scale = nS.texture.get_size() / (Vector2.ONE*Global.TILESIZE)
	
	add_child(nS)
	s = nS
	s.name = "s"
	
	draw_idle_animation()
	
	var time: float = 0.2
	randomize()
	var randomPOS: Vector2 = Vector2(rand_range(-64.0, 32.0), rand_range(-64.0, 32.0))
	var randomROT: float = rand_range(-0.5, 0.5)
	tween.interpolate_property(s, "scale", s.scale+Vector2.ONE*1.5, s.scale, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(s, "modulate:a", s.modulate.a, 1.0, time)
	tween.interpolate_property(s, "position", s.position+randomPOS, s.position, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(s, "rotation", randomROT, s.rotation, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()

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
