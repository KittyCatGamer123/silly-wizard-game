extends ColorRect

@onready var level_list: VBoxContainer = $ScrollContainer/VBoxContainer

func _ready() -> void:
	for id in GameTools.LevelScenes.keys():
		var btn: Button = Button.new()
		level_list.add_child(btn)
		btn.pressed.connect(GameTools.change_level.bind(int(id)))
		
		if id == -99:
			btn.text = "Intermediate"
		else:
			btn.text = "Level " + str(id)
