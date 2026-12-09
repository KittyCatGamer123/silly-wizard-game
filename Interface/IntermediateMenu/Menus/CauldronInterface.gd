extends ColorRect
class_name CauldronInterface

@export var interface_reference: GameUI
@export var shop_reference: ShopInterface
@export var purchase_interface: PurchaseScreen

@onready var cauldron_options: VBoxContainer = $Menu/CauldronOptions
@onready var cauldron_anim: AnimationPlayer = $AnimationPlayer
var cauldron_option_scene = preload("res://Interface/IntermediateMenu/ShopItem.tscn")

func _ready() -> void:
	visible = false

func open_menu() -> void:
	interface_reference.player_reference.Active = false
	visible = true
	cauldron_anim.play("display")

func close_menu() -> void:
	cauldron_anim.play_backwards("display")
	await cauldron_anim.animation_finished
	interface_reference.player_reference.Active = true
	visible = false

func cauldron_item_purchased(shop_data: Dictionary, item_data: Dictionary, inventory_item_data: Dictionary) -> void:
	match shop_data["Type"]:
		ShopItem.ShopIds.Tome: 
			# If evolution, remove two tomes and add to list
			# If item being evolved is in hotbar, replace hotbar item with new item
			# Else, put into inventory
			var evolution_requirements: PackedStringArray = item_data["CraftRequires"].split("+", false)
			
			# TODO: Fix up for further evolutions if needed
			if len(evolution_requirements) == 2:
				var item_1 = GameTools.get_dict_by_keyval(GameData.PlayerInventory["Weapons"], "Id", evolution_requirements[0])
				var item_1_idx = GameData.PlayerInventory["Weapons"].find(item_1)
				
				var item_2 = GameTools.get_dict_by_keyval(GameData.PlayerInventory["Weapons"], "Id", evolution_requirements[1])
				var item_2_idx = GameData.PlayerInventory["Weapons"].find(item_2)
				
				var crafted_tome_data = GameData.get_merged_tomes(item_1, item_2)
				
				# Remove item 2, Move new item into item 1
				GameData.PlayerInventory["Weapons"][item_1_idx] = crafted_tome_data
				GameData.remove_inventory_weapon(item_2_idx)
				
				if GameData.CurrentLoadoutIndex == item_1_idx:
					GameData.set_loadout_weapon(item_1_idx)
				
				interface_reference.major_player_values_changed()
			
			elif len(evolution_requirements) == 1:
				var from_tome = GameTools.get_dict_by_keyval(GameData.PlayerInventory["Weapons"], "Id", evolution_requirements[0])
				
				# Inherit engraving
				if from_tome.has("Engraving"):
					inventory_item_data["Engraving"] = from_tome["Engraving"]
				
				var from_tome_index: int = GameData.PlayerInventory["Weapons"].find(from_tome)
				GameData.PlayerInventory["Weapons"][from_tome_index] = inventory_item_data
				
				if GameData.CurrentLoadoutIndex == from_tome_index:
					GameData.set_loadout_weapon(from_tome_index)
				
				interface_reference.major_player_values_changed()
			
			else:
				GameData.PlayerInventory["Weapons"].append(inventory_item_data)
		
		ShopItem.ShopIds.Engraving:
			var crafted_engrave: Dictionary = GameData.get_base_engrave_itemtype(shop_data["ItemId"])
			GameData.PlayerInventory["Engravings"].append(crafted_engrave)
		_:
			print("Item purchase unsupported, not added to inventory.") 
	
	for item in cauldron_options.get_children():
		if item is ShopItem:
			(item as ShopItem).update_affordability()
	
	shop_reference.update_inventory_interfaces()
	purchase_interface.purchase_animation(shop_data)

func set_shop_items(shop_items: Array) -> void:
	for n in cauldron_options.get_children():
		n.queue_free()
	
	#speech_bubble_values = []
	
	for item in shop_items:
		var option: ShopItem = cauldron_option_scene.instantiate()
		option.shop_reference = shop_reference
		cauldron_options.add_child(option)
		option.set_shop_data(item)
		#speech_bubble_values.append(speech_bubble_comparasion(item))
