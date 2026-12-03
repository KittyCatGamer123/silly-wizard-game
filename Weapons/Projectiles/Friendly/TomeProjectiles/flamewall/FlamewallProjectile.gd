extends FireballProjectile
class_name FlamewallProjectile

var firering_scene = preload("res://Weapons/Projectiles/Friendly/TomeProjectiles/flamewall/fire_ring.tscn")

func summon_ball() -> void:
	var fr = firering_scene.instantiate()
	fr.global_position = projectile_rigidbody.global_position
	get_tree().current_scene.call_deferred("add_child", fr)
	end_projectile()

func onEnemyHit(enemy_entity: Enemy) -> void:
	summon_ball()

func onDummyHit(dummy_entity: TrainingDummy) -> void:
	summon_ball()
