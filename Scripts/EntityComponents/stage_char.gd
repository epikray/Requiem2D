class_name StageChar
extends Node2D

enum State {ALIVE, FLED, DOWN, DEAD}

@export var entityName : String

@export var controller : SCharController
@export var view : CharView

# TODO: Defer to a dataManager =)
@export var dataRes: CharDataRes
var data : CharData

# TODO: Defer action handling to a new node.
var def_actions : Dictionary[int, Ability]
var spec_actions : Array[Ability]

var my_team : Array[StageChar] 
var enemy_team : Array[StageChar] 

var sel_target : StageChar

var ci : CombatService.CombatInstance

var state : State

# TEMP
@export var debugLabel : Label

# no health
signal char_fled
signal char_down
signal char_dead

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# TODO: Eh... icky but its hard to get around it.
	#if controller is SCharController_P:
		#Global.hud.state.focusedPlayer = self
	
	#data = Global.charDataServer.request(dataRes, entityName, self)
	controller.cDefaultAction.connect(_handleCommand_DefaultAction)
	controller.cSpecialAction.connect(_handleCommand_SpecialAction)
	controller.cNavTarget.connect(_handleCommand_NavTarget)
	controller.cCancelAction.connect(_handleCommand_CancelAction)
	controller.cTryFlee.connect(_handleCommand_TryFlee)
	
	def_actions = data.dupe_def_actions()
	for ablKey in def_actions:
		add_child(def_actions[ablKey]) 
		
	spec_actions = data.dupe_spec_actions()
	for abl in spec_actions:
		add_child(abl) 
		
	#print(name, ": my ci is ", ci)	
	state = State.ALIVE
	if (debugLabel) : debugLabel.text = ""
	pass # Replace with function body.

func _enter_tree() -> void:
	data = Global.charDataServer.request(dataRes, entityName, self)
	pass

func _exit_tree() -> void:
	Global.charDataServer.release(entityName, self)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if(debugLabel) : debugLabel.text = State.keys()[state]
	
	if(state == State.DEAD):
		return
	
	if (data.health < 0):
		state = State.DEAD
	
	if (Input.is_physical_key_pressed(Key.KEY_P)):
		print("stamina in data ", data.char_name, " : ", data.stamina)
		pass
	if (Input.is_physical_key_pressed(Key.KEY_O)):
		var rng = RandomNumberGenerator.new()
		data.stamina = floor(rng.randf()*100)
		pass
	if controller.i_dir.x > 0.5:
		sel_target = enemy_team[0]
	if controller.i_dir.x < -0.5:
		sel_target = my_team[0]
	
	pass
	
func _handleCommand_DefaultAction(num: int) -> void:
	print(name, " Doing default action ", num)
	
	if (def_actions.has(num)):
		var context : Ability.Context = Ability.Context.new()
		context.user = self
		context.target = sel_target
		def_actions[num].execute(context)
		print(name, " Doing default ability ", num)
	else :
		print(name, " tried doing null ability ", num)	
	
	pass
	
func _handleCommand_SpecialAction(num: int) -> void:
	print(name, " Doing Special action ", num)
	# Abilities grant actions. You need the *ability* "Slash" to do the *action* slash
	# data.spec_actions[num].execute(self, sel_target)
	
func _handleCommand_NavTarget(dir : Vector2i) -> void:
	print(name, " Moving targetting ", dir)
	# Target selection is an 'ability' that can be turned off
	# self.targetSelect.execute(self, sel_target, dir)
	
func _handleCommand_CancelAction() -> void:
	# How do we cancel action in a clean way?
	pass

func _handleCommand_TryFlee() -> void:
	print("%s ran from battle" % my_team[0])
	Global.combatService
	state = State.FLED
	pass
