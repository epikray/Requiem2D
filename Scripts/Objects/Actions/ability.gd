extends Node2D
class_name Ability

enum state{INACTIVE, WINDUP, ACTION, COOLDOWN, RESET}
var cState : state

# Can be not set, then it's not used
@export var warmupExec : Node
@export var warmupFX : ActionFX
@export var activeExec : Node
@export var activeFX : ActionFX
@export var cooldownExec : Node
@export var cooldownFX : ActionFX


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
			cState = newState
			if (warmupExec):
				warmupExec.init()
				if (warmupFX):
					warmupFX.play()
			else: 
				_changeState(state.ACTION)
			pass
		state.ACTION:
			cState = newState
			if (warmupExec):
				warmupExec.resolve()
			
			if (activeExec):
				activeExec.init()
				if (activeFX):
					activeFX.play()
			else: 
				_changeState(state.COOLDOWN)
			pass	
		state.COOLDOWN:
			cState = newState 
			if (activeExec):
				activeExec.resolve()
			
			if (cooldownExec):
				cooldownExec.init()
				if (cooldownFX):
					cooldownFX.play()
			else: 
				_changeState(state.RESET)
			pass
		state.RESET:
			# resolve what ever is active
			_stop()
			cState = newState
			pass
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	match (cState) :
		state.INACTIVE :
			pass
		state.WINDUP :
			if (warmupExec):
				warmupExec.active(delta)
			pass
		state.ACTION :
			if (activeExec):
				warmupExec.active(delta)
			pass
		state.COOLDOWN :
			if (cooldownExec):
				cooldownExec.active(delta)
			pass	
		state.RESET : 
			_changeState(state.INACTIVE)
			pass
	pass
	
func _play() -> void:
	#if (action_fx) :
		#action_fx.start()
	pass

func _stop() -> void:
	#if (action_fx) :
		#action_fx.queueCancel()
	pass

func execute(user: StageChar) -> void:
	_changeState(state.WINDUP)
	pass

func cancel() -> void:
	active = false
	pass
