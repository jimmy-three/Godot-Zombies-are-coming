extends Panel

@onready var pos_tween = create_tween()
@onready var original_scale = scale
var scale_tween
var self_info
var tip_num = 3

func _ready() -> void:
	self_info = weight_random_info()
	pos_tween.tween_property(self, "position:y", Global.window_size.y*0.5 - size.y / 2, 0.5).set_trans(Tween.TRANS_SPRING)
	pivot_offset = size / 2
	$Sprite2D.texture = self_info[0]
	$CenterContainer/Title.text = self_info[1]
	$CenterContainer/Title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Content.text = self_info[2]
	$Content.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	pass

func _on_mouse_entered() -> void:
	kill_tween(scale_tween)
	scale_tween = create_tween()
	scale_tween.tween_property(self, "scale", original_scale * 1.15, 0.2).set_trans(Tween.TRANS_SINE)

func _on_mouse_exited() -> void:
	kill_tween(scale_tween)
	scale_tween = create_tween()
	scale_tween.tween_property(self, "scale", original_scale, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func kill_tween(tween: Tween):
	if tween and tween.is_valid():
		tween.kill()

func weight_random_info():
	var total = 0
	for i in Global.supply.values():
		total += i[3]
	var num = randi_range(1, total)
	for i in Global.supply.values():
		num -= i[3]
		if num <= 0:
			return i

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		self_info[4].call()
		if self_info[5]:
			Global.supply.erase(self_info)
		for i in range(tip_num):
			$"..".get_node("SupplyTip" + str(i)).queue_free()
		get_tree().paused = false
		Global.pause_permit = true
		Global.supply_progress -= $"../SupplyProgressBar".max_value
		$"../SupplyProgressBar".max_value += 10
