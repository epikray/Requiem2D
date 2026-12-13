extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.screenEffectService.curtainFullyUp.connect(whenUp)
	Global.screenEffectService.curtainFullyDown.connect(whenDown)
	Global.screenEffectService.curtainDown()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func whenDown() -> void:
	print("Curtain is down")
	Global.screenEffectService.curtainUp()
	pass
	
func whenUp() -> void:
	print("Curtain is up")
	#Global.screenEffectService.curtainDown()
	pass
