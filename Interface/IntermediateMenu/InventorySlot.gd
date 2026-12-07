extends Button
class_name InventorySlot

var inventory_interface_ref: InventoryInterface = null
@onready var item_icon: TextureRect = $ItemIcon
@onready var engrave_icon: TextureRect = $EngravingIcon

var inventory_index: int = -1
var slot_type: String = ""
var slot_data: Dictionary = {}
var is_selected: bool = false

const slot_actives = {
	false: Color("cbcbcb"),
	true: Color(1.572, 1.032, 0.0)
}

func set_slot_data(_slot_type: String, inventory_data: Dictionary) -> void:
	slot_type = _slot_type
	slot_data = inventory_data
	engrave_icon.visible = false
	disabled = (slot_type != "Weapons")
	
	match slot_type:
		"Weapons":
			item_icon.texture = GameData.get_weapon_sprite(inventory_data["Id"])
			
			var engrav = inventory_data.get("Engraving", null)
			if engrav != null:
				if !inventory_data["Engraving"].is_empty():
					engrave_icon.texture = GameData.get_engraving_sprite(inventory_data["Engraving"]["Id"])
					engrave_icon.visible = true
		
		"Engravings":
			item_icon.texture = GameData.get_engraving_sprite(inventory_data["Id"])
	
	update_slot()

func update_slot() -> void:
	if slot_type == "Weapons":
		is_selected = (GameData.CurrentLoadoutIndex == inventory_index)
		self_modulate = slot_actives[is_selected]

func slot_selected() -> void:
	if is_selected or (slot_type != "Weapons"):
		return
	
	inventory_interface_ref.inventory_weapon_selected(self)
