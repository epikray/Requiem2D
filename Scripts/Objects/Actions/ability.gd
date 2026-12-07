extends Node2D
class_name Ability

class Context:
	var user : StageChar
	var target : StageChar

enum state{INACTIVE, WINDUP, ACTION, COOLDOWN, RESET}
var cState : state

# Can be not set, then it's not used
@export var warmupExec : ActionExec
@export var warmupFX : ActionFX
@export var activeExec : ActionExec
@export var activeFX : ActionFX
@export var cooldownExec : ActionExec
@export var cooldownFX : ActionFX

@export var proper_name : String
@export var icon : Texture2D

# All info in the context should be references, as their state undoubtably change during the abilitys exec
var currentContext : Context

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cState = state.INACTIVE
	if warmupExec : warmupExec.done.connect(_changeState.bind(state.ACTION))
	if activeExec : activeExec.done.connect(_changeState.bind(state.COOLDOWN))
	if cooldownExec : cooldownExec.done.connect(_changeState.bind(state.RESET))
	
	pass # Replace with function body.

func _changeState(newState: state) -> void:
	if(cState == newState):
		# No op
		return
		
	match (newState):
		state.INACTIVE:
			print(name, " switch to INACTIVE")
			cState = newState
			pass
		state.WINDUP:
			print(name, " switch to WINDUP")
			cState = newState
			if (warmupExec):
				warmupExec.init(currentContext)
				if (warmupFX):
					warmupFX.play()
			else: 
				_changeState(state.ACTION)
			pass
		state.ACTION:
			print(name, " switch to ACTION")
			cState = newState
			if (warmupExec):
				warmupExec.resolve()
			
			if (activeExec):
				activeExec.init(currentContext)
				if (activeFX):
					activeFX.play()
			else: 
				_changeState(state.COOLDOWN)
			pass	
		state.COOLDOWN:
			print(name, " switch to COOLDOWN")
			cState = newState 
			if (activeExec):
				activeExec.resolve()
			
			if (cooldownExec):
				cooldownExec.init(currentContext)
				if (cooldownFX):
					cooldownFX.play()
			else: 
				_changeState(state.RESET)
			pass
		state.RESET:
			print(name, " switch to RESET")
			# resolve what ever is active
			cState = newState
			if (cooldownExec):
				cooldownExec.resolve()
			currentContext = null
			pass
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	match (cState) :
		state.INACTIVE :
			pass
		state.WINDUP :
			if (warmupExec):
				warmupExec.execute(delta)
			pass
		state.ACTION :
			if (activeExec):
				activeExec.execute(delta)
			pass
		state.COOLDOWN :
			if (cooldownExec):
				cooldownExec.execute(delta)
			pass	
		state.RESET : 
			_changeState(state.INACTIVE)
			pass
	pass
	
func _play() -> void:
	pass

func _stop() -> void:
	pass

func execute(context: Context) -> void:
	currentContext = context
	_changeState(state.WINDUP)
	pass

func cancel() -> void:
	_changeState(state.RESET)
	pass
