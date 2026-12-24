extends CanvasLayer

onready var staff_button = $"left&right/staff_button"


func _ready():
	staff_button.connect("pressed", self, "_on_staff_button_pressed")



# staff ui
# logic
func _on_staff_button_pressed():
	Global.emit_signal("playerAttack")
