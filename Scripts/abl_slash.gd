extends Ability

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
# Execute can also be delegated by any object that has execute Method
func execute(user : StageChar) -> void:
	_play()
	print(user.name, " executing ability Slash on ", user.sel_target.name);
	pass

func _play() -> void:
	action_fx.start()
	pass

func _stop() -> void:
	action_fx.queueCancel()
	pass
