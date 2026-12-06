extends Ability

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
# Execute can also be delegated by any object that has execute Method
func execute(context: AbilityContext) -> void:
	_play()
	print(context.user.name, " executing ability Slash on ", context.target.name);
	pass

func _play() -> void:
	pass

func _stop() -> void:
	pass
