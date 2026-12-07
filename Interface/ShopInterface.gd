extends Control
class_name ShopInterface

@onready var interface_reference: GameUI = get_parent()
@onready var info_bubble: NinePatchRect = $CauldronInterface/Menu/Bubble

@onready var inventory_menu: ColorRect = $InventoryInterface
@onready var inventory_grid: GridContainer = $InventoryInterface/Menu/ScrollContainer/GridContainer
@onready var inventory_animator: AnimationPlayer = $InventoryInterface/Menu/AnimationPlayer
var inventory_slot_scene = preload("res://Interface/IntermediateMenu/InventorySlot.tscn")

@onready var cauldron_menu: ColorRect = $CauldronInterface
@onready var cauldron_options: VBoxContainer = $CauldronInterface/Menu/CauldronOptions
@onready var cauldron_anim: AnimationPlayer = $CauldronInterface/AnimationPlayer
var cauldron_option_scene = preload("res://Interface/IntermediateMenu/ShopItem.tscn")
var speech_bubble_values = []

@onready var purchase_screen: ColorRect = $PurchaseScreen
@onready var purchase_animator: AnimationPlayer = $PurchaseScreen/AnimationPlayer
@onready var purchase_particles: GPUParticles2D = $PurchaseScreen/Charging
@onready var purchase_particle_release: GPUParticles2D = $PurchaseScreen/Release
@onready var purchase_item_anim: TextureRect = $PurchaseScreen/Item
@onready var purchase_timer: Timer = $PurchaseScreen/AnimationDuration
@onready var purchase_item_name: Label = $PurchaseScreen/Confirmation
var purchase_anim_await_confirm: bool = false

var info_bubble_tween: Tween = null

func _ready() -> void:
	inventory_menu.visible = false
	cauldron_menu.visible = false
	info_bubble.modulate = Color(1,1,1,0)
	
	purchase_screen.visible = false
	purchase_animator.play("RESET")
	purchase_particles.emitting = false
	purchase_particle_release.emitting = false
	
	update_inventory_menu()

func _process(_delta: float) -> void:
	if !purchase_timer.is_stopped():
		var ratio: float = 1 - (purchase_timer.time_left / purchase_timer.wait_time)
		
		var shake_range: float = lerpf(0, 20, ratio)
		var shake_origin = Vector2(568.0, 343.0)
		var shake_position = Vector2(randf_range(-shake_range, shake_range), randf_range(-shake_range, shake_range))
		purchase_item_anim.position = shake_origin + shake_position
		
		var colour_range: Color = lerp(Color("ffff"), Color(1.825, 1.825, 1.825), ratio)
		purchase_item_anim.self_modulate = colour_range
		
		var speed_range: float = lerpf(1, 15, ratio)
		purchase_particles.speed_scale = speed_range

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed() and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			purchase_anim_await_confirm = false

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
			
			slot.intermediate_reference = self
			slot.inventory_index = inventory_idx
			slot.set_slot_data(key, item)
			
			inventory_idx += 1

func inventory_weapon_selected(slot: InventorySlot) -> void:
	GameData.set_loadout_weapon(slot.inventory_index)
	interface_reference.player_reference.update_loadout(GameData.CurrentPlayerLoadout)
	interface_reference.major_player_values_changed()
	
	for item in inventory_grid.get_children():
		(item as InventorySlot).update_slot()

func open_inventory() -> void:
	inventory_animator.play("display")
	inventory_menu.visible = true

func close_inventory() -> void:
	inventory_animator.play_backwards("display")
	await inventory_animator.animation_finished
	interface_reference.player_reference.Active = true
	inventory_menu.visible = false

func open_cauldron() -> void:
	interface_reference.player_reference.Active = false
	cauldron_menu.visible = true
	cauldron_anim.play("display")

func close_cauldron() -> void:
	cauldron_anim.play_backwards("display")
	await cauldron_anim.animation_finished
	interface_reference.player_reference.Active = true
	cauldron_menu.visible = false

func cauldron_item_purchased(shop_data: Dictionary, item_data: Dictionary) -> void:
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
				var new_tome = GameData.get_base_weapon_itemtype(shop_data["ItemId"])
				var from_tome = GameTools.get_dict_by_keyval(GameData.PlayerInventory["Weapons"], "Id", evolution_requirements[0])
				
				# Inherit engraving
				if from_tome.has("Engraving"):
					new_tome["Engraving"] = from_tome["Engraving"]
				
				var from_tome_index: int = GameData.PlayerInventory["Weapons"].find(from_tome)
				GameData.PlayerInventory["Weapons"][from_tome_index] = new_tome
				
				if GameData.CurrentLoadoutIndex == from_tome_index:
					GameData.set_loadout_weapon(from_tome_index)
				
				interface_reference.major_player_values_changed()
			
			else:
				var item = GameTools.get_dict_by_keyval(GameData.WeaponData, "Id", shop_data["ItemId"])
				GameData.PlayerInventory["Weapons"].append(item)
	
	for item in cauldron_options.get_children():
		if item is ShopItem:
			(item as ShopItem).update_affordability()
	
	update_inventory_menu()
	_purchase_animation(shop_data)

func _purchase_animation(item_data: Dictionary) -> void:
	var item_texture = null
	var item_name = ""
	
	match item_data["Type"]:
		# TODO: Implement animations for Accessories and skip it if Instant items
		ShopItem.ShopIds.Tome: 
			item_texture = GameData.get_weapon_sprite(item_data["ItemId"])
			item_name = "TOME"
		
		ShopItem.ShopIds.Engraving: 
			item_texture = GameData.get_engraving_sprite(item_data["ItemId"])
			item_name = "ENGRAVING"
	
	purchase_item_anim.texture = preload("res://Entities/Essence/Essence.png")
	purchase_item_name.text = item_name + " CRAFTED"
	
	var anim_startpos = purchase_item_anim.global_position
	purchase_screen.visible = true
	purchase_animator.play("animation")
	await purchase_animator.animation_finished
	purchase_timer.start()
	
	await purchase_timer.timeout
	purchase_item_anim.texture = item_texture
	purchase_item_anim.global_position = anim_startpos
	purchase_particles.emitting = false
	purchase_particle_release.emitting = true
	purchase_animator.play("completed")
	purchase_item_anim.self_modulate = Color("ffff")
	
	purchase_anim_await_confirm = true
	while (purchase_anim_await_confirm):
		await get_tree().process_frame
	
	purchase_animator.play("end")
	await purchase_animator.animation_finished
	
	purchase_screen.visible = false
	purchase_animator.play("RESET")

func set_shop_items(shop_items: Array) -> void:
	for n in cauldron_options.get_children():
		n.queue_free()
	
	speech_bubble_values = []
	
	for item in shop_items:
		var option: ShopItem = cauldron_option_scene.instantiate()
		option.shop_reference = self
		cauldron_options.add_child(option)
		option.set_shop_data(item)
		#speech_bubble_values.append(speech_bubble_comparasion(item))

func speech_bubble_comparasion(shop_item) -> Dictionary:
	match shop_item["Type"]:
		ShopItem.ShopIds.Tome:
			var current_weapon = GameData.CurrentPlayerLoadout["Weapon"]
			var new_tome = GameTools.get_dict_by_keyval(GameData.WeaponData, "Id", shop_item["ItemId"])
			return {
				"Damage": { "Before": current_weapon["Damage"], "After": new_tome["BaseDamage"] },
				"Knockback": { "Before": current_weapon["Knockback"], "After": new_tome["Knockback"] },
				"Use Time": { "Before": current_weapon["UseTime"], "After": new_tome["UseTime"] },
				"Lifetime": { "Before": current_weapon["Lifetime"], "After": new_tome["Lifetime"] },
				"Speed": { "Before": current_weapon["ProjSpeed"], "After": new_tome["ProjSpeed"] },
				"Mana": { "Before": current_weapon["Mana"], "After": new_tome["Mana"] },
			}
	
	return {}

func item_hover(item: ShopItem, is_entered: bool) -> void:
	# Unused now due to time constraints
	return
	
	#if !is_entered:
		#if (info_bubble_tween != null):
			#if (info_bubble_tween.is_running()): 
				#await info_bubble_tween.finished
		#
		#info_bubble_tween = create_tween()
		#info_bubble_tween.tween_property(info_bubble, "modulate", Color(1,1,1,0), 0.1)
	#else:
		#if (info_bubble_tween != null):
			#if (info_bubble_tween.is_running()): 
				#await info_bubble_tween.finished
		#
		#info_bubble.global_position.y = item.global_position.y
		#info_bubble_tween = create_tween()
		#info_bubble_tween.tween_property(info_bubble, "modulate", Color(1,1,1,1), 0.1)
