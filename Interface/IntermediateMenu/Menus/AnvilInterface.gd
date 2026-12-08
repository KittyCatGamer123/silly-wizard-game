extends ColorRect
class_name AnvilInterface

@export var interface_reference: GameUI
@export var shop_interface_ref: ShopInterface
@export var purchase_screen_reference: PurchaseScreen

@onready var anvil_anim: AnimationPlayer = $AnimationPlayer
@onready var anvil_tome_slotlist: GridContainer = $Menu/InvMenu/TomeInv/GridContainer
@onready var anvil_engrave_slotlist: GridContainer = $Menu/InvMenu/EngravInv/GridContainer
var anvil_slot_scene = preload("res://Interface/IntermediateMenu/AnvilSlot.tscn")

@onready var anvil_tome_slot: Button = $Menu/InvMenu/ComboContainer/TomeSlot
@onready var anvil_tome_icon: TextureRect = $Menu/InvMenu/ComboContainer/TomeSlot/Icon

@onready var anvil_engrave_slot: Button = $Menu/InvMenu/ComboContainer/EngravingSlot
@onready var anvil_engrave_icon: TextureRect = $Menu/InvMenu/ComboContainer/EngravingSlot/Icon

@onready var anvil_result_slot: NinePatchRect = $Menu/InvMenu/ComboContainer/ResultSlot
@onready var anvil_result_tome: TextureRect = $Menu/InvMenu/ComboContainer/ResultSlot/WeaponIcon
@onready var anvil_result_engrave: TextureRect = $Menu/InvMenu/ComboContainer/ResultSlot/WeaponIcon/EngravingIcon

@onready var anvil_combine_confirm: Button = $Menu/BottomButtons/Merge

var tome_slot_id: String = ""
var tome_slot_idx: int = -1
var engraving_slot_id: String = ""
var engraving_slot_idx: int = -1

func _ready() -> void:
	visible = false
	setup_signals()
	reset_recipe_selection()

func setup_signals() -> void:
	anvil_tome_slot.pressed.connect(func():
		tome_slot_id = ""
		update_recipe_selection()
	)
	
	anvil_engrave_slot.pressed.connect(func():
		engraving_slot_id = ""
		update_recipe_selection()
	)

func reset_recipe_selection() -> void:
	tome_slot_id = ""
	engraving_slot_id = ""
	update_recipe_selection()

func open_menu() -> void:
	interface_reference.player_reference.Active = false
	visible = true
	anvil_anim.play("display")

func close_menu() -> void:
	anvil_anim.play_backwards("display")
	await anvil_anim.animation_finished
	interface_reference.player_reference.Active = true
	visible = false

func update_recipe_selection() -> void:
	anvil_combine_confirm.disabled = false
	
	var tome_active: bool = (tome_slot_id != "")
	if tome_active:
		var sprite = GameData.get_weapon_sprite(tome_slot_id)
		anvil_tome_icon.texture = sprite
		anvil_result_tome.texture = sprite
	else:
		anvil_combine_confirm.disabled = true
	
	anvil_tome_icon.visible = tome_active
	anvil_result_tome.visible = tome_active
	anvil_tome_slot.disabled = !tome_active
	
	var engrave_active: bool = (engraving_slot_id != "")
	if engrave_active:
		var sprite = GameData.get_engraving_sprite(engraving_slot_id)
		anvil_engrave_icon.texture = sprite
		anvil_result_engrave.texture = sprite
	else:
		anvil_combine_confirm.disabled = true
	
	anvil_engrave_icon.visible = engrave_active
	anvil_result_engrave.visible = engrave_active
	anvil_engrave_slot.disabled = !engrave_active
	
	anvil_result_tome.visible = (!anvil_combine_confirm.disabled)

func confirm_merge() -> void:
	purchase_screen_reference.merge_animation(tome_slot_id, engraving_slot_id)
	
	# Apply engraving
	var changing_tome: Dictionary = GameData.PlayerInventory["Weapons"][tome_slot_idx]
	var inheriting_engrave: Dictionary = GameData.PlayerInventory["Engravings"][engraving_slot_idx]
	changing_tome["Engraving"] = inheriting_engrave
	
	GameData.PlayerInventory["Weapons"][tome_slot_idx] = changing_tome
	GameData.PlayerInventory["Engravings"].remove_at(engraving_slot_idx)
	
	if GameData.CurrentLoadoutIndex == tome_slot_idx:
		GameData.set_loadout_weapon(tome_slot_idx)
	
	shop_interface_ref.update_inventory_interfaces()
	interface_reference.major_player_values_changed()
	reset_recipe_selection()

func update_anvil_slots() -> void:
	for item in anvil_tome_slotlist.get_children(): item.queue_free()
	for item in anvil_engrave_slotlist.get_children(): item.queue_free()
	
	var idx = 0
	for tome in GameData.PlayerInventory["Weapons"]:
		var slot: AnvilSlot = anvil_slot_scene.instantiate()
		slot.anvil_interface_reference = self
		anvil_tome_slotlist.add_child(slot)
		slot.set_slot_data(ShopItem.ShopIds.Tome, tome, idx)
		idx += 1
	
	idx = 0
	for engrav in GameData.PlayerInventory["Engravings"]:
		var slot: AnvilSlot = anvil_slot_scene.instantiate()
		slot.anvil_interface_reference = self
		anvil_engrave_slotlist.add_child(slot)
		slot.set_slot_data(ShopItem.ShopIds.Engraving, engrav, idx)
		idx += 1

func selected_anvil_slots(type: ShopItem.ShopIds, item_id: String, inv_idx: int) -> void:
	if type == ShopItem.ShopIds.Tome:
		tome_slot_id = item_id
		tome_slot_idx = inv_idx
		
	elif type == ShopItem.ShopIds.Engraving:
		engraving_slot_id = item_id
		engraving_slot_idx = inv_idx
	
	update_recipe_selection()
