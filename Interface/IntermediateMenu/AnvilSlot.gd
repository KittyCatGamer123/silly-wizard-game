extends Button
class_name AnvilSlot

var intermediate_reference: ShopInterface = null
var anvil_interface_reference: AnvilInterface = null
@onready var item_icon: TextureRect = $ItemIcon
@onready var engrave_icon: TextureRect = $EngravingIcon

var slot_type: ShopItem.ShopIds
var slot_data: Dictionary = {}
var inventory_idx: int = 0

const slot_actives = {
	false: Color("cbcbcb"),
	true: Color(1.572, 1.032, 0.0)
}

func set_slot_data(_slot_type: ShopItem.ShopIds, inventory_data: Dictionary, inv_idx: int) -> void:
	slot_type = _slot_type
	slot_data = inventory_data
	inventory_idx = inv_idx
	
	engrave_icon.visible = false
	
	if slot_type == ShopItem.ShopIds.Tome:
		item_icon.texture = GameData.get_weapon_sprite(inventory_data["Id"])
		disabled = false
		
		if !inventory_data["Engraving"].is_empty():
			engrave_icon.texture = GameData.get_engraving_sprite(inventory_data["Engraving"]["Id"])
			engrave_icon.visible = true
			disabled = true
		
	elif slot_type == ShopItem.ShopIds.Engraving:
		item_icon.texture = GameData.get_engraving_sprite(inventory_data["Id"])
		disabled = false
	
	set_selected_status(false)

func set_selected_status(is_active: bool) -> void:
	self_modulate = slot_actives[is_active]

func on_slot_selected() -> void:
	anvil_interface_reference.selected_anvil_slots(slot_type, slot_data["Id"], inventory_idx)
