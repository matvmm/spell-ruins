extends CanvasLayer

onready var staff_button = $"left&right/staff_button"
onready var staff_top = $"left&right/staff/top"
onready var staff_handle = $"left&right/staff/handle"
onready var staff_bottom = $"left&right/staff/bottom"
onready var staff_extra = $"left&right/staff/extra"
onready var healthbar = $bottom/health/healthbar
onready var health_label = $bottom/health/health_label


func _ready():
	staff_button.connect("pressed", self, "_on_staff_button_pressed")
	Global.connect("playerChangeHealth", self, "draw_health")
	Global.connect("playerDamage", self, "draw_health")
	
	draw_staff()
	draw_health()



# staff ui
# logic
func _on_staff_button_pressed():
	Global.emit_signal("playerAttack")




# drawing
func draw_staff():
	staff_top.texture_normal.region = Global.modules["top"][Global.player["modules"]["top"]]["txtr"]
	staff_handle.texture_normal.region = Global.modules["handle"][Global.player["modules"]["handle"]]["txtr"]
	staff_bottom.texture_normal.region = Global.modules["bottom"][Global.player["modules"]["bottom"]]["txtr"]
	staff_extra.texture_normal.region = Global.modules["extra"][Global.player["modules"]["extra"]]["txtr"]

func draw_health():
	healthbar.max_value = Global.player["maxhealth"]
	healthbar.value = Global.player["health"]
	health_label.text = str(Global.player["health"]) + " / " + str(Global.player["maxhealth"])
