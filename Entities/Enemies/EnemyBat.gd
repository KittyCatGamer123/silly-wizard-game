class_name EnemyBat extends Enemy

@onready var wakeup_area: Area2D = $WakeupRadius

var is_awake: bool = false
var has_flapped: bool = false

var can_dive: bool = false
var is_diving: bool = false
var dive_target: Vector2 = Vector2.ZERO
var dive_time: float = 0.0
const dive_duration: float = 1.0

@export var flap_force: float = 250.0

func init_enemy_data() -> void:
	var enemy = GameTools.get_dict_by_keyval(GameData.EnemyData, "Entity", "Bat")
	
	health = enemy["Health"]
	contact_damage = enemy["Damage"]
	knockback_force = enemy["Kb"]
	knockback_resist = enemy["KbResist"]
	knockback_friction = enemy["KbFriction"]
	essence_drop = enemy["Essence"]

func init_enemy() -> void:
	anin_sprite.play("idle")
	
	attack_area.set_deferred("monitoring", false)
	attack_area.set_deferred("monitorable", false)
	
	wakeup_area.set_deferred("monitoring", true)
	wakeup_area.set_deferred("monitorable", true)
	
	visible = true

func movement_handling(delta: float) -> void:
	if is_awake:
		if is_diving:
			var dir = global_position.direction_to(dive_target)
			velocity += dir * accel_speed * delta
			
			dive_time += delta
			if dive_time >= dive_duration:
				stop_diving()
				return
		else:
			var dir = global_position.direction_to(target.global_position)
			
			velocity.x += dir.x * accel_speed * delta
			velocity.x = clamp(velocity.x, -max_speed, max_speed)
			
			var distance_clamp = clamp(dir.y / 0.5, 0, 1)
			anin_sprite.speed_scale = lerpf(3, 1, distance_clamp)
			
			if (anin_sprite.animation == "flap"):
				if (anin_sprite.frame == 1) and !has_flapped:
					velocity.y = -flap_force
					has_flapped = true
				elif (anin_sprite.frame == 2):
					has_flapped = false
			
			anin_sprite.flip_h = (target.global_position.x - global_position.x > 0)
			roll_dive_opportunity()

func roll_dive_opportunity() -> void:
	# First check: Check if allowed to dive
	if !can_dive:
		return
	
	# Second check: Within a good angle
	var dir = global_position.direction_to(target.global_position).x
	const range_requirement: float = 0.4
	if dir <= range_requirement and dir >= -range_requirement:
		return
	
	# Third check: Roll chances
	var dive_chance: float = 5.0
	if randf_range(0,100) >= dive_chance:
		return
	
	start_diving()

func start_diving() -> void:
	is_diving = true
	can_dive = false
	dive_time = 0.0
	
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	dive_target = target.global_position
	velocity = Vector2.ZERO
	
	anin_sprite.play("dive")

func stop_diving() -> void:
	is_diving = false
	dive_time = 0.0
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	anin_sprite.play("flap")
	
	await get_tree().create_timer(5).timeout
	can_dive = true

func summon_enemy() -> void:
	wakeup_area.set_deferred("monitoring", false)
	wakeup_area.set_deferred("monitorable", false)
	
	var wakeup_speed: float = 0.2
	anin_sprite.play("wakeup")
	await create_tween().tween_property(anin_sprite, "rotation_degrees", 180, wakeup_speed).finished
	
	is_awake = true
	anin_sprite.rotation_degrees = 0
	anin_sprite.play("flap")
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	attack_area.set_deferred("monitoring", true)
	attack_area.set_deferred("monitorable", true)
	
	await get_tree().create_timer(3).timeout
	can_dive = true

func wakeup_radius_entered(area: Area2D) -> void:
	if area.get_parent() is Player:
		summon_enemy()
