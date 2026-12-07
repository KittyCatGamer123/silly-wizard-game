extends Control
class_name ShopInterface

@onready var interface_reference: GameUI = get_parent()
@onready var info_bubble: NinePatchRect = $CauldronInterface/Menu/Bubble
var speech_bubble_values = []

@onready var inventory_interface: InventoryInterface = $InventoryInterface
@onready var cauldron_interface: CauldronInterface = $CauldronInterface
@onready var anvil_interface: AnvilInterface = $AnvilInterface
@onready var purchase_interface: PurchaseScreen = $PurchaseScreen

var info_bubble_tween: Tween = null

func _ready() -> void:
	info_bubble.modulate = Color(1,1,1,0)
	update_inventory_interfaces()

func update_inventory_interfaces() -> void:
	inventory_interface.update_inventory_menu()
	anvil_interface.update_anvil_slots()

func open_menu(menu: ColorRect, menu_animator: AnimationPlayer) -> void:
	interface_reference.player_reference.Active = false
	menu.visible = true
	menu_animator.play("display")

func close_menu(menu: ColorRect, menu_animator: AnimationPlayer) -> void:
	menu_animator.play_backwards("display")
	await menu_animator.animation_finished
	interface_reference.player_reference.Active = true
	menu.visible = false

func open_inventory() -> void: inventory_interface.open_menu()
func open_cauldron() -> void: cauldron_interface.open_menu()
func open_anvil() -> void: anvil_interface.open_menu()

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

# Unused now due to time constraints
func item_hover(item: ShopItem, is_entered: bool) -> void:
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
