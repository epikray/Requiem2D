class_name ScreenEffectService
extends CanvasLayer

## TODO: This needs to be attached to a canvaslayer for it to follow the viewport

@export var fadeToBlack : Control

signal curtainFullyUp
signal curtainFullyDown	
	
func _ready() -> void:
	pass
	
func _process(delta: float) -> void:
	if fadeToBlack.cur_cutoff <= 0.0:
		curtainFullyUp.emit()
	elif fadeToBlack.cur_cutoff >= 1.0:
		curtainFullyDown.emit()
	pass
	
func curtainUp() -> void:
	fadeToBlack.fadeToClear()
	pass

	
func curtainDown() -> void:
	fadeToBlack.fadeToBlack()
	pass
