extends Button
class_name ShopItem

enum ShopIds { Tome, Engraving, Accessory, Instant }

var ShopData: Dictionary = {
	"Type": ShopIds.Tome,
	"ItemId": "basic"
}

## The data in relation to the Shop Type (eg WeaponData)
var ItemData: Dictionary = {}

## Inventory version of data 
var InventoryItemData: Dictionary = {}

var ItemPurchased: bool = false
var ItemCost: int = 999

var shop_reference: ShopInterface

@onready var item_icon: TextureRect = $Icon
@onready var item_engrave: TextureRect = $Icon/Engrave
@onready var item_title: Label = $Title
@onready var item_desc: Label = $Desc
@onready var item_evolution: HBoxContainer = $Evolution
@onready var item_disabled_overlay: NinePatchRect = $DisabledOverlay
@onready var item_purchased_tick: Label = $DisabledOverlay/Tick
@onready var item_essence_label: Label = $EssenceContainer/Cost
@onready var item_copy_counter: Label = $Count

var item_requirement_scene = preload("res://Interface/IntermediateMenu/ShopItemRequirement.tscn")
var item_plus_scene = preload("res://Interface/IntermediateMenu/plus.tscn")

func set_shop_data(incoming_shop_data: Dictionary) -> void:
	ShopData = incoming_shop_data
	
	# Getting data for item based on type
	match ShopData["Type"]:
		ShopIds.Tome:
			ItemData = GameTools.get_dict_by_keyval(GameData.WeaponData, "Id", ShopData["ItemId"])
			InventoryItemData = GameData.get_base_weapon_itemtype(ShopData["ItemId"])
			ItemCost = ItemData["EssenceCost"]
		
		ShopIds.Engraving:
			ItemData = GameTools.get_dict_by_keyval(GameData.EngravingData, "Id", ShopData["ItemId"])
			InventoryItemData = GameData.get_base_engrave_itemtype(ShopData["ItemId"])
			ItemCost = ItemData["EssenceCost"]
	
	set_shop_visuals()
	update_affordability()

func set_shop_visuals() -> void:
	match ShopData["Type"]:
		ShopIds.Tome:
			item_icon.texture = GameData.get_weapon_sprite(ItemData["Id"])
			item_engrave.visible = false
			item_title.text = ItemData["Name"] + " Tome"
			item_desc.text = ItemData["Desc"]
			
			if !ItemData["CraftRequires"].is_empty():
				var evolves = ItemData["CraftRequires"].split("+")
				
				for child in item_evolution.get_children():
					if (child is EvolveRequirementDisplay) or (child is PlusIcon):
						child.queue_free()
				
				for idx in len(evolves):
					if idx > 0:
						item_evolution.add_child(item_plus_scene.instantiate())
					
					var tome_id = evolves[idx]
					var evolve_data = GameTools.get_dict_by_keyval(GameData.WeaponData, "Id", tome_id)
					var evolve_node: EvolveRequirementDisplay = item_requirement_scene.instantiate()
					
					item_evolution.add_child(evolve_node)
					evolve_node.requirement_icon.texture = GameData.get_weapon_sprite(tome_id)
					evolve_node.requirement_name.text = evolve_data["Name"]
				item_evolution.visible = true
			else:
				item_evolution.visible = false
		
		ShopIds.Engraving:
			item_icon.texture = GameData.get_weapon_sprite(GameData.CurrentPlayerLoadout["Weapon"]["Id"])
			item_engrave.texture = GameData.get_engraving_sprite(ItemData["Id"])
			item_engrave.visible = true
			item_title.text = ItemData["Name"] + " Engraving"
			item_desc.text = ItemData["Desc"]
			item_evolution.visible = false
		
		_:
			item_icon.texture = GameData.get_weapon_sprite("-1")
			item_engrave.visible = false
			item_title.text = "ID:"+ ShopData["ItemId"]
			item_desc.text = "Unknown Shop Item"
			item_evolution.visible = false
		
	item_essence_label.text = GameTools.value_commas(ItemCost)
	item_title.material.set_shader_parameter("text_size", item_title.size)

func update_affordability() -> void:
	var enough_essence: bool = (GameData.Essence >= ItemCost)
	var required_tomes: bool = true
	
	if ShopData["Type"] == ShopIds.Tome:
		var evolutions = ItemData["CraftRequires"].split("+")
		if (len(evolutions) > 0) and evolutions[0] != "":
			# If one of the evolutions is now missing, cannot purchase item
			if len(GameTools.get_mutliple_dicts_by_keyval(GameData.PlayerInventory["Weapons"], "Id", evolutions[0])) == 0:
				required_tomes = false
	
	item_disabled_overlay.visible = (!enough_essence or !required_tomes) or (ItemPurchased)
	disabled = (!enough_essence or !required_tomes) or (ItemPurchased)
	item_purchased_tick.visible = (ItemPurchased)

func _mouse_entered() -> void:
	shop_reference.item_hover(self, true)
	get_tree().create_tween().tween_method(
		func(value): item_title.material.set_shader_parameter("shine_progress", value), 
		0.0, 1, 0.2)

func _mouse_exited() -> void:
	shop_reference.item_hover(self, false)
	(item_title.material as ShaderMaterial).set_shader_parameter("shine_progress", 0.0)

func item_pressed() -> void:
	GameData.Essence -= ItemCost
	ItemPurchased = true
	update_affordability()
	
	shop_reference.cauldron_interface.cauldron_item_purchased(ShopData, ItemData, InventoryItemData)
