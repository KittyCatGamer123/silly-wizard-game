extends Area2D
class_name TrainingDummy

var angular_gravity: float = 25.0
var damping: float = 0.45
var start_angle: float = 0.0

var attack_area: Area2D = self
var health: float = 999

var angular_velocity: float = 0.0

func _physics_process(delta: float) -> void:
	var angular_accel: float = -angular_gravity * sin(rotation)
	angular_velocity += angular_accel * delta
	angular_velocity *= pow(damping, delta)
	rotation += angular_velocity * delta

func add_impulse(force: float) -> void:
	angular_velocity += force

func recieve_hit(dmg: float, incoming_knockback: float, src_position: Vector2) -> void:
	var dir = sign((src_position - global_position).x)
	add_impulse((incoming_knockback/50) * dir)
