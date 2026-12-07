extends ColorRect
class_name InventoryInterface

@export var interface_reference: GameUI
@export var shop_interface_reference: ShopInterface

@onready var inventory_grid: GridContainer = $Menu/ScrollContainer/GridContainer
@onready var inventory_animator: AnimationPlayer = $Menu/AnimationPlayer
var inventory_slot_scene = preload("res://Interface/IntermediateMenu/InventorySlot.tscn")

func _ready() -> void:
	visible = false

func open_menu() -> void:
	interface_reference.player_reference.Active = false
	inventory_animator.play("display")
	visible = true

func close_menu() -> void:
	inventory_animator.play_backwards("display")
	await inventory_animator.animation_finished
	interface_reference.player_reference.Active = true
	visible = false

func update_inventory_menu() -> void:
	for item in inventory_grid.get_children():
		item.queue_free()
	
	# Double iteration so that we go in preferred order
	var current_inventory = GameData.PlayerInventory
	var inventory_idx: int = 0
	
	for key in current_inventory.keys():
		for item in current_inventory[key]:
			var slot: InventorySlot = inventory_slot_scene.instantiate()
			inventory_grid.add_child(slot)
			
			slot.inventory_interface_ref = self
			slot.inventory_index = inventory_idx
			slot.set_slot_data(key, item)
			
			inventory_idx += 1

func inventory_weapon_selected(slot: InventorySlot) -> void:
	GameData.set_loadout_weapon(slot.inventory_index)
	interface_reference.player_reference.update_loadout(GameData.CurrentPlayerLoadout)
	interface_reference.major_player_values_changed()
	
	for item in inventory_grid.get_children():
		(item as InventorySlot).update_slot()
