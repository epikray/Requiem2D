class_name CombatService
extends Node

## What does this do?
## Takes care of the nonvisual gameplay management of Combat.
## 1. Setting up who should be on what side.
## 2. Tracking if and how combat should resolve.

## So what does the Level/Field and Stage do? The visual things and node manipulation
## 1. Instanciate Character nodes
## 2. Transition animations between field and stage.

enum Resolution {FLEE, VICTORY, DEFEAT}
enum Phase {}

class CombatInstance:
	var caller : FieldChar
	var subject : FieldChar
	var players : Array[StageChar]
	var enemies : Array[StageChar]
	var phase : Phase

signal newCombatInstance(CombatInstance)

signal combatResolve(CombatInstance, Resolution)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func requestCombat(caller: FieldChar, subject: FieldChar) -> void: 
	# If we can make character parties exist in Entity list this will be very cool and clean
	var ci : CombatInstance = CombatInstance.new()
	ci.caller = caller
	ci.subject = subject
	# Who is the player? Whoever has a PC_Controller
	if caller.controller is FCharController_P:
		ci.players = caller.get_party()
		ci.enemies = subject.get_party()
	else:
		ci.enemies = caller.get_party()
		ci.players = subject.get_party()
		
	for char in ci.players:
		char.ci = ci
		
	for char in ci.ene:
		char.ci = ci
		
	newCombatInstance.emit(ci)
	# incase this can fail we should return bool 
	pass
	
#func requestResolve(ci, )

func placeInCombatInstance() -> void: 
	pass

func prepareBattle() -> void:
	pass
	
func beginBattle() -> void:
	pass
