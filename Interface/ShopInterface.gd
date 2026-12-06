extends Control
class_name ShopInterface

@onready var interface_reference: GameUI = get_parent()
@onready var info_bubble: NinePatchRect = $CauldronInterface/Menu/Bubble

@onready var cauldron_menu: ColorRect = $CauldronInterface
@onready var cauldron_options: VBoxContainer = $CauldronInterface/Menu/CauldronOptions
@onready var cauldron_anim: AnimationPlayer = $CauldronInterface/AnimationPlayer
var cauldron_option_scene = preload("res://Interface/IntermediateMenu/ShopItem.tscn")
var speech_bubble_values = []

var info_bubble_tween: Tween = null

func _ready() -> void:
	cauldron_menu.visible = false
	info_bubble.modulate = Color(1,1,1,0)

func open_cauldron() -> void:
	interface_reference.player_reference.Active = false
	cauldron_menu.visible = true
	cauldron_anim.play("display")

func close_cauldron() -> void:
	cauldron_anim.play_backwards("display")
	await cauldron_anim.animation_finished
	interface_reference.player_reference.Active = true
	cauldron_menu.visible = false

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
