extends Node

var score = 0
@onready var score_label: Label = $"Score Label"

func add_point():
	score += 1
	print(score)
	score_label.text = " Congrats
	You have collected " + str(score) + " coins"
