extends MainGame
class_name Intermediate

var cauldron_items = []
var shop_interface_reference: ShopInterface = null

@onready var cauldron_object: Area2D = $Cauldron
@onready var anvil_object: Area2D = $Anvil

func _ready() -> void:
	super._ready()
	
	randomize()
	#seed(3333361550)
	
	shop_interface_reference = game_interface.intermediate_ui
	
	$Cauldron/Sprite2D.play("cauldron")
	$Anvil/Sprite2D.play("anvil")
	
	roll_shop_content()

## Randomise seed and print into terminal
func new_seed() -> void:
	randomize()
	var rand_seed = randi()
	seed(rand_seed)
	print(rand_seed)

func roll_shop_content() -> void:
	cauldron_items = []
	
	# Always allow a Tome after first level
	if GameData.LEVEL == 1:
		cauldron_items.append(generate_shop_item(ShopItem.ShopIds.Tome))
	
	# Loop for no duplicates
	# If we just can't get a good roll, limit options
	for try in range(0,15):
		var item = generate_shop_item()
		
		if not (item in cauldron_items):
			cauldron_items.append(item)
			if len(cauldron_items) == 3:
				break
	
	cauldron_items.sort_custom(func(a,b): return int(a["Type"]) < int(b["Type"]))
	shop_interface_reference.cauldron_interface.set_shop_items(cauldron_items)

func generate_shop_item(item_type_override: ShopItem.ShopIds = -1) -> Dictionary:
	# Template
	var shop_item = {
		"Type": ShopItem.ShopIds.Engraving,
		"ItemId": ""
	}
	
	if item_type_override == -1:
		var item_type: ShopItem.ShopIds = get_weighted_item_type()
		shop_item["Type"] = item_type
	else:
		shop_item["Type"] = item_type_override
	
	if shop_item["Type"] == ShopItem.ShopIds.Tome:
		# 60% Evolution if possible, 40% Basic
		var evolution_options = find_evolution_options()
		var luck_roll: int = randi_range(1,10)
		
		if (!evolution_options.is_empty()) and (luck_roll <= 6):
			shop_item["ItemId"] = evolution_options.pick_random()
		else:
			var base_tome = GameData.get_base_weapon_itemtype("basic")
			shop_item["ItemId"] = base_tome["Id"]
		
	elif shop_item["Type"] == ShopItem.ShopIds.Engraving:
		shop_item["ItemId"] = GameData.EngravingData.pick_random()["Id"]
	
	return shop_item

const item_type_weights = {
	ShopItem.ShopIds.Tome: 50,
	ShopItem.ShopIds.Engraving: 30,
	#ShopItem.ShopIds.Accessory: 5,
	#ShopItem.ShopIds.Instant: 10
}

var total_item_weights: int = -1

## Picks a ShopID for shop generation using weighted values
func get_weighted_item_type() -> ShopItem.ShopIds:
	if total_item_weights == -1:
		for weight in item_type_weights.values(): 
			total_item_weights += weight
	
	var roll: int = randi_range(1, total_item_weights)
	for shop_id in item_type_weights:
		roll -= item_type_weights[shop_id]
		if roll <= 0:
			return shop_id
	
	return ShopItem.ShopIds.Tome

## Searches through Player Inventory to see if there are any evolutions available.
## Returns a list of Tome IDs for Evolutions
func find_evolution_options() -> Array:
	var available_evolutions = []
	var owned_tomes = []
	
	for tome in GameData.PlayerInventory["Weapons"]:
		owned_tomes.append(tome["Id"])
	
	for tome in GameData.WeaponData:
		var requirements: PackedStringArray = tome["CraftRequires"].split("+")
		var can_evolve: bool = true
		if len(requirements) < 1: continue
		
		# Check whether the player owns every required tome.
		for required_tome in requirements:
			if not owned_tomes.has(required_tome):
				can_evolve = false
				break
		
		if can_evolve:
			available_evolutions.append(tome["Id"])
	
	return available_evolutions

func _input(event: InputEvent) -> void:
	if event.is_action_released("interact"):
		if (game_player.damage_area in cauldron_object.get_overlapping_areas()) and game_player.Active:
			game_player.Active = false
			game_interface.intermediate_ui.open_cauldron()
			
		elif (game_player.damage_area in anvil_object.get_overlapping_areas()) and game_player.Active:
			game_player.Active = false
			game_interface.intermediate_ui.open_anvil()
	
	elif event.is_action_released("inventory_toggle"):
		if game_player.Active:
			game_player.Active = false
			game_interface.intermediate_ui.open_inventory()

func enter_cauldron(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(game_interface.tooltip_use_cauld, "self_modulate", Color(1,1,1,1), 0.2)

func exit_cauldron(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(game_interface.tooltip_use_cauld, "self_modulate", Color(1,1,1,0), 0.2)

func enter_anvil(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(game_interface.tooltip_use_anvil, "self_modulate", Color(1,1,1,1), 0.2)

func exit_anvil(area: Area2D) -> void:
	if area.get_parent() is Player:
		create_tween().tween_property(game_interface.tooltip_use_anvil, "self_modulate", Color(1,1,1,0), 0.2)
