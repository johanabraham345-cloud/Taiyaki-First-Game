extends Area2D

var player_near: bool = false
@export_multiline var message: String = "test"
@export var texture: Texture2D
@onready var box: PanelContainer = $PanelContainer
@onready var label: Label = $PanelContainer/Label

func _ready() -> void:
	box.hide()
	label.text = message
	if texture:
		$Sprite2D.texture = texture

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("sign_interact"):
		box.visible = not box.visible

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		box.hide()
