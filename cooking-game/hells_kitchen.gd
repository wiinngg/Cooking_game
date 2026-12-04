extends Node2D

@onready var plate = $Plate
@onready var cooker = $Cooker

var item_held = 'none'
var balance = 0
var total_burgers_sold = 0

func _ready():
	$CanvasLayer/HBoxContainer/burgers_sold.text = ' Total burgers sold: ' + str(total_burgers_sold) + " "
	$CanvasLayer/HBoxContainer/balance.text = ' Balance: ' + str(balance) + "$ "
	$IngredientsLayer/TomatoButton.pressed.connect(func(): on_ingredient_pressed('tomato'))
	$IngredientsLayer/LettuceButton.pressed.connect(func(): on_ingredient_pressed('lettuce'))
	$IngredientsLayer/MeatButton.pressed.connect(func(): on_ingredient_pressed('meat'))
	$IngredientsLayer/CheeseButton.pressed.connect(func(): on_ingredient_pressed('cheese'))
	$IngredientsLayer/BunButton.pressed.connect(func(): on_ingredient_pressed('bun'))
	$Cooker/CookerButtom.pressed.connect(func(): on_cooker_pressed())


func on_ingredient_pressed(name: String):
	if name == 'meat':
		if not cooker.is_busy:
			cooker.start_cooking()
		return
	plate.add_ingredient(name)
