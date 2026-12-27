extends CanvasLayer

var inspecting: bool = false

onready var left_right = $"left&right"
onready var staff_button = $"left&right/staff_button"
onready var info_button = $"left&right/info_button"
onready var staff_top = $"left&right/staff/top"
onready var staff_handle = $"left&right/staff/handle"
onready var staff_bottom = $"left&right/staff/bottom"
onready var staff_extra = $"left&right/staff/extra"
onready var healthbar = $bottom/health/healthbar
onready var health_label = $bottom/health/health_label
onready var level_label = $top/level/Label
onready var info_window = $info_window
onready var info_icon = $info_window/vbox/hbox/icon
onready var info_name_label = $info_window/vbox/hbox/name_label
onready var info_desc_label = $info_window/vbox/desc_label
onready var info_bg = $info_window/bg


func _ready():
	staff_button.connect("pressed", self, "_on_staff_button_pressed")
	info_button.connect("pressed", self, "_on_info_button_pressed")
	Global.connect("playerChangeHealth", self, "draw_health")
	Global.connect("playerDamage", self, "draw_health")
	info_bg.connect("pressed", self, "info_bg_pressed")
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		button.connect("pressed", self, "_on_staff_slot_pressed", [i])
	
	draw_buttons()
	draw_staff()
	draw_health()
	draw_level()

func _input(event):
	if Input.is_action_just_pressed("INFO"):
		_on_info_button_pressed()



# staff ui
# logic
func _on_staff_button_pressed():
	Global.emit_signal("playerAttack")

func _on_info_button_pressed():
	info_window.hide()
	inspecting = not inspecting
	info_button.modulate = Color(0.5, 0.5, 0.5, 1.00) if inspecting else Color.white

func info_bg_pressed():
	info_window.hide()

func _on_staff_slot_pressed(slot: String):
	var module: Dictionary = Global.modules[slot][Global.player["modules"][slot]]
	var titleModule: String = module["name"]
	var descModule: String = module["desc"]
	var txtrModule: Rect2 = module["txtr"]
	draw_info(titleModule, descModule, txtrModule, load("res://sprites/staff/staff1.png"))



# drawing
func draw_info(title: String, desc: String, region: Rect2, atlas: Texture):
	var icon = AtlasTexture.new()
	icon.atlas = atlas
	icon.region = region
	
	info_icon.texture = icon
	info_name_label.text = title
	info_desc_label.text = desc
	info_window.show()

func draw_staff():
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		var txtr = Global.modules[i][Global.player["modules"][i]]["txtr"]
		
		if txtr != null:
			button.show()
			button.texture_normal.region = txtr
		else:
			button.hide()

func draw_health():
	healthbar.max_value = Global.player["maxhealth"]
	healthbar.value = Global.player["health"]
	health_label.text = str(Global.player["health"]) + " / " + str(Global.player["maxhealth"])

func draw_level():
	level_label.text = str(Global.level)

func draw_buttons():
	staff_button.visible = Global.settings["show_staff_button"]
	info_button.visible = Global.settings["show_info_button"]
