extends MainGame
class_name Intermediate

@onready var tooltip_use_cauld: RichTextLabel = $GameUI/UseCauldron
@onready var tooltip_use_anvil: RichTextLabel = $GameUI/UseAnvil

func _ready() -> void:
	super._ready()
	
	$Cauldron/Sprite2D.play("cauldron")
	$Anvil/Sprite2D.play("anvil")
	
	tooltip_use_cauld.self_modulate = Color(1,1,1,0)
	tooltip_use_anvil.self_modulate = Color(1,1,1,0)

func enter_cauldron(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(tooltip_use_cauld, "self_modulate", Color(1,1,1,1), 0.2)

func exit_cauldron(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(tooltip_use_cauld, "self_modulate", Color(1,1,1,0), 0.2)

func enter_anvil(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(tooltip_use_anvil, "self_modulate", Color(1,1,1,1), 0.2)

func exit_anvil(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(tooltip_use_anvil, "self_modulate", Color(1,1,1,0), 0.2)
