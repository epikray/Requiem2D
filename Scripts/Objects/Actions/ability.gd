extends Node2D
class_name Ability

enum state{INACTIVE, WINDUP, ACTION, COOLDOWN, RESET}
var cState : state

# If we make a resource with a callable execute(), we can make Ability extremely versatile,
# and remove our need to extend it for every Ability
@export var windup_time: float
@export var action_time: float

@export var impact_data : Array[ImpactData]
@export var impact_queue : Array[float]
# Can be not set, then it's not used

@export var executeObj : Node

# Can be not set, than execute is instantly used.
@export var action_fx : ActionFX

@export var proper_name : String
@export var icon : Texture2D

var active : bool
var start_itime : int
var rem_ftime : float



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cState = state.INACTIVE
	pass # Replace with function body.

func _changeState(newState: state) -> void:
	if(cState == newState):
		# No op
		return
		
	match (newState):
		state.INACTIVE:
			cState = newState
			pass
		state.WINDUP:
			start_itime = Time.get_ticks_msec()
			rem_ftime = windup_time + action_time
			_play()
			cState = newState
			pass
		state.ACTION:
			cState = newState
			pass	
		state.COOLDOWN:
			if (executeObj.has_method("execute")): 
				executeObj.execute()
			cState = newState 
			pass
		state.RESET:
			rem_ftime = 0
			_stop()
			cState = newState
			pass
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	match (cState) :
		state.INACTIVE :
			_doInactive(delta)
			pass
		state.WINDUP :
			_doWindup(delta)
			pass
		state.ACTION :
			_doAction(delta)
			pass
		state.COOLDOWN :
			_doCooldown(delta)
			pass	
		state.RESET : 
			_doReset()
			pass
	pass

func _doInactive(delta: float) -> void:
	pass

func _doWindup(delta: float) -> void:
	rem_ftime -= delta
	pass	
	
func _doAction(delta: float) -> void:
	rem_ftime -= delta
	pass
	
func _doCooldown(delta: float) -> void:
	rem_ftime -= delta
	pass

func _doReset() -> void:
	pass

func _play() -> void:
	if (action_fx) :
		action_fx.start()
	pass

func _stop() -> void:
	if (action_fx) :
		action_fx.queueCancel()
	pass

func execute(user: StageChar) -> void:
	_changeState(state.WINDUP)
	pass

func cancel() -> void:
	active = false
	pass
