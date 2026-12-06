class_name StageChar
extends Node2D

@export var entityName : String

@export var controller : SCharController
@export var view : CharView
@export var dataRes: CharDataRes
var data = CharData

var my_team : Array[StageChar] 
var enemy_team : Array[StageChar] 

var sel_target : StageChar

signal request_resolve_battle

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# TODO: Eh... icky but its hard to get around it.
	if controller is SCharController_P:
		Global.hud.state.focusedPlayer = self
	
	#data = Global.charDataServer.request(dataRes, entityName, self)
	controller.cDefaultAction.connect(_handleCommand_DefaultAction)
	controller.cSpecialAction.connect(_handleCommand_SpecialAction)
	controller.cNavTarget.connect(_handleCommand_NavTarget)
	controller.cCancelAction.connect(_handleCommand_CancelAction)
	controller.cTryFlee.connect(_handleCommand_TryFlee)
	
	for ablKey in data.def_actions:
		# Data is instanced by CharDataServer. Then we take ownership of the abilities, add_child().
		# Then once we leave the tree because fighting is done we destroy the ability. Resultinging
		# in def_actions having holding a reference to our freed ability.
		# Orphaned nodes added to this node 
		add_child(data.def_actions[ablKey]) 
	pass # Replace with function body.

func _enter_tree() -> void:
	data = Global.charDataServer.request(dataRes, entityName, self)
	pass

func _exit_tree() -> void:
	Global.charDataServer.release(entityName, self)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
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
	
	pass
	
func _handleCommand_DefaultAction(num: int) -> void:
	print(name, " Doing default action ", num)
	
	if (data.def_actions.has(num)):
		## TODO: BUG HERE! Leaving and returning to a fight turns this into a freed ref.
		var context : Ability.Context = Ability.Context.new()
		context.user = self
		context.target = sel_target
		data.def_actions[num].execute(context)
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
	request_resolve_battle.emit()
	pass
