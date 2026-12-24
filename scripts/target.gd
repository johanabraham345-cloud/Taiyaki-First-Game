extends Area2D

@export var gate: Node
var hit: bool = false

func _ready() -> void:
	$Sprite2D.show()
	$Hit.hide()
func _on_body_entered(body: Node2D) -> void:
	if hit:
		return
	if body.is_in_group("bullets") and not body.hit_wall:
		hit = true
		$Sprite2D.hide()
		$Hit.show()
		$Hit.play("hit")
		gate.target_hit()
