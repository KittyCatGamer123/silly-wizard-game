extends ColorRect
class_name AnvilInterface

@export var interface_reference: GameUI

@onready var anvil_anim: AnimationPlayer = $AnimationPlayer
@onready var anvil_tome_slotlist: GridContainer = $Menu/InvMenu/TomeInv/GridContainer
@onready var anvil_engrave_slotlist: GridContainer = $Menu/InvMenu/EngravInv/GridContainer
@onready var anvil_tome_slot: Button = $Menu/InvMenu/ComboContainer/TomeSlot
@onready var anvil_engrave_slot: Button = $Menu/InvMenu/ComboContainer/EngravingSlot
@onready var anvil_result_slot: NinePatchRect = $Menu/InvMenu/ComboContainer/ResultSlot
var anvil_slot_scene = preload("res://Interface/IntermediateMenu/AnvilSlot.tscn")

func _ready() -> void:
	visible = false

func open_menu() -> void:
	interface_reference.player_reference.Active = false
	visible = true
	anvil_anim.play("display")

func close_menu() -> void:
	anvil_anim.play_backwards("display")
	await anvil_anim.animation_finished
	interface_reference.player_reference.Active = true
	visible = false

func update_anvil_slots() -> void:
	for item in anvil_tome_slotlist.get_children(): item.queue_free()
	for item in anvil_engrave_slotlist.get_children(): item.queue_free()
	
	for tome in GameData.PlayerInventory["Weapons"]:
		var slot: AnvilSlot = anvil_slot_scene.instantiate()
		anvil_tome_slotlist.add_child(slot)
		slot.set_slot_data(ShopItem.ShopIds.Tome, tome)
	
	for engrav in GameData.PlayerInventory["Engravings"]:
		var slot: AnvilSlot = anvil_slot_scene.instantiate()
		anvil_engrave_slotlist.add_child(slot)
		slot.set_slot_data(ShopItem.ShopIds.Engraving, engrav)
