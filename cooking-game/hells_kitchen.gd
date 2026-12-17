extends Node2D

@onready var plate = $Plate
@onready var cooker = $Cooker

var item_held = 'none'
var balance = 0
var total_burgers_sold = 0

func _ready():
	AudioServer.set_bus_volume_db(0, -32)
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
	$IngredientsLayer/AudioSteamPlayer.play()
	plate.add_ingredient(name)
	
func on_cooker_pressed():
	if cooker.burned:
		cooker.reset()
		return
	if cooker.cooked and not plate.top_bun_added and plate.bottom_bun_added:
		on_ingredient_pressed('cooked_meat')
		cooker.reset()
		
func reset_plate() -> void:
	if $Plate/burger.get_child_count() > 0:
		for i in $Plate/burger.get_children():
			i.queue_free()
	plate.stack = []
	plate.bottom_bun_added = false
	plate.meat_added = false
	plate.top_bun_added = false
	plate.top_bun_added = false
	plate.has_cheese = false
	plate.plate_name = 'none'
	plate.meat_counter = 0
	
func _on_plate_button_pressed() -> void:
	if item_held == 'none' and plate.top_bun_added:
		item_held = $Plate.plate_name
		
func append_balance(type):
	if type == 'cola':
		balance += 2.99
	elif type == 'hamburger':
		balance += 5.99
	elif type == 'cheese_burger':
		balance += 9.99
	elif type == 'double_cheese_burger':
		balance += 14.99
	elif type == 'double_meat_burger':
		balance += 13.99
	if not type == 'cola':
		total_burgers_sold += 1
	$CanvasLayer/HBoxContainer/burgers_sold.text = ' Total burgers sold: ' + str(total_burgers_sold) + " "
	$CanvasLayer/HBoxContainer/balance.text = ' Balnce: ' + str(balance) + "$ "
	$MoneyAppendedSound.play()
	save_setting()
	
func remove_balance(type):
	if type == 'cola': 
		balance -= 0.99
	elif type == 'hamburger' or type == 'cheese_burger':
		balance -= 1.99
	elif type == 'double_cheese_burger' or type == 'double_meat_burger':
		balance -= 2.99
	$CanvasLayer/HBoxContainer/balance.text = 'Balance: ' + str(balance) + "$ "
	$MoneyRemovedSound.play()
	save_setting()
	
func trash_button() -> void:
	$TrashSound.play()
	if not item_held == 'cola' and not item_held == 'none':
		reset_plate()
	item_held = 'none'
	
	
var _loaded = false
var _save_path = 'user://burger.ingredients'
func _enter_tree():
	if _loaded:
		printerr("Error: Settings is an Autoload singleton and it shoudn't be instanced elsewhere. ")
		printerr("Please delete the instance at: " + String(get_path()))
	else:
		_loaded = true
		
	if FileAccess.file_exists(_save_path):
		var file = FileAccess.open(_save_path, FileAccess.READ)
		var data = file.get_var()
		if data == null: return
		if "balance" in data:
			balance = data["balance"]
		if "total_burgers_sold" in data:
			total_burgers_sold = data["total_burgers_sold"]
		file.close()
	else:
		save_setting()
		
func save_setting():
	var file = FileAccess.open(_save_path,FileAccess.WRITE)
	var data = {
		"balance": balance,
		'total_burgers_sold': total_burgers_sold,
	}
	file.store_var(data)
	file.close()
	
func _process(delta):
	$HoldingLabel.text = "Holding: " + item_held.replace("_", " ")
	$TimeLabel.text = "Time: " + str(int($ShiftTimer.time_left))
	
	
		
		 


func _on_shift_timer_timeout() -> void:
	$ShiftOverLabel.text = "SHIFT OVER!\nBalance: $" + str(snapped(balance, 0.01)) + "\nBurgers sold: " + str(total_burgers_sold)
	$ShiftOverLabel.show()
	$RestartButton.show()
	get_tree().paused = true

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
