extends ColorRect
class_name PurchaseScreen

@onready var purchase_animator: AnimationPlayer = $AnimationPlayer
@onready var purchase_particles: GPUParticles2D = $Charging
@onready var purchase_particle_release: GPUParticles2D = $Release
@onready var purchase_item_anim: TextureRect = $Item
@onready var purchase_engrav_anim: TextureRect = $Item/Engrave
@onready var purchase_timer: Timer = $AnimationDuration
@onready var purchase_item_name: Label = $Confirmation
var purchase_anim_await_confirm: bool = false

func _ready() -> void:
	purchase_animator.play("RESET")
	purchase_particles.emitting = false
	purchase_particle_release.emitting = false
	visible = false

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

func purchase_animation(item_data: Dictionary) -> void:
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
	purchase_engrav_anim.visible = false
	
	var anim_startpos = purchase_item_anim.global_position
	visible = true
	purchase_animator.play("animation")
	await purchase_animator.animation_finished
	purchase_particle_release.visible = true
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
	
	visible = false
	purchase_particle_release.visible = false
	purchase_animator.play("RESET")

func merge_animation(tome_id: String, engraving_id: String) -> void:
	purchase_item_anim.texture = GameData.get_weapon_sprite(tome_id)
	purchase_engrav_anim.texture = GameData.get_engraving_sprite(engraving_id)
	
	purchase_item_name.text = "ITEMS MERGED"
	purchase_engrav_anim.visible = false
	
	var anim_startpos = purchase_item_anim.global_position
	visible = true
	purchase_animator.play("animation")
	await purchase_animator.animation_finished
	purchase_timer.start()
	
	await purchase_timer.timeout
	purchase_engrav_anim.visible = true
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
	
	visible = false
	purchase_animator.play("RESET")
