class_name CombatService
extends Node

## What does this do?
## Takes care of the nonvisual gameplay management of Combat.
## 1. Setting up who should be on what side.
## 2. Tracking if and how combat should resolve.

## So what does the Level/Field and Stage do? The visual things and node manipulation
## 1. Instanciate Character nodes
## 2. Transition animations between field and stage.

enum Resolution {NONE, FLEE, VICTORY, PARTIAL_VICTORY, DEFEAT}
enum Phase {INACTIVE, PREP, ACTIVE, RESOLVE}

class CombatInstance:
	var caller : FieldChar
	var subject : FieldChar
	var players : Array[StageChar]
	var enemies : Array[StageChar]
	var phase : Phase

# TODO: If we need more instance and stage pairs, we create a dictionary of ci_keys and index positions.
# then get activeStage or activeCombatInstance[ci_keys[key]]
var activeCombatInstance : CombatInstance
var activeStage : Stage

signal newCombatInstance(CombatInstance)
signal combatResolve(CombatInstance, Resolution)
signal cleanupCombatInstance(CombatInstance, Stage)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# TODO: Make a state machine. State machine is such a good pattern.
# 		Honestly I can see a different structure for this whole CombatInstance procedure.
# 		Level requests/constructs a CombatInstance node under itself, it may have a stage,
#		it may be combat on the field. But we have a good separation of Stage and Combat which I like.
#		!Hold off for the moment! We still are not sure if 'multiple combats' are needed
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (!activeCombatInstance): return
	if (activeCombatInstance.phase != Phase.ACTIVE): return
	
	var res = _check_for_resolve(activeCombatInstance)
	if(res != Resolution.NONE): combatResolve.emit(activeCombatInstance, res)
	
	pass

func _check_for_resolve(ci: CombatInstance) -> Resolution:
	var playersOutOfCombat : int = 0
	var playersFled : int = 0
	var playersDead : int = 0
	var enemiesOutOfCombat : int = 0
	var enemiesFled : int = 0
	var enemiesDead : int = 0
	
	for char in ci.players : 
		match (char.state):
			StageChar.State.ALIVE:
				pass
			StageChar.State.FLED:
				playersFled += 1
				playersOutOfCombat += 1
				pass
			StageChar.State.DOWN:
				playersOutOfCombat += 1
				pass
			StageChar.State.DEAD:
				playersDead += 1
				playersOutOfCombat += 1
				pass
		pass
		
	for char in ci.enemies : 
		match (char.state):
			StageChar.State.ALIVE:
				pass
			StageChar.State.FLED:
				enemiesFled += 1
				enemiesOutOfCombat += 1
				pass
			StageChar.State.DOWN:
				enemiesOutOfCombat += 1
				pass
			StageChar.State.DEAD:
				enemiesDead += 1
				enemiesOutOfCombat += 1
				pass
		pass
		
	print("POOC: ", playersOutOfCombat, " PF: ", playersFled, " PD: ", playersDead,
		  "\nEOOC: ", enemiesOutOfCombat, " EF: ", enemiesFled, " ED: ", enemiesDead)
		
	if (playersOutOfCombat == ci.players.size() and playersFled > 0):
		return Resolution.FLEE
		
	if (playersOutOfCombat == ci.players.size()):
		return Resolution.DEFEAT
		
	if (enemiesOutOfCombat == ci.enemies.size() and enemiesFled > 0):
		return Resolution.PARTIAL_VICTORY
		
	if (enemiesOutOfCombat == ci.enemies.size()):
		return Resolution.VICTORY
	
	return Resolution.NONE

func requestCombat(caller: FieldChar, subject: FieldChar) -> void: 
	# If we can make character parties exist in Entity list this will be very cool and clean
	
	# We shouldn't have the same FieldChars in multiple Instances
	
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
		
	for char in ci.enemies:
		char.ci = ci
		
	newCombatInstance.emit(ci)
	# incase this can fail we should return bool 
	pass
	
# will return a key if the vectorization above is done 
func registerCombatInstance(ci: CombatInstance, stage: Stage) -> void: 
	
	activeCombatInstance = ci
	activeStage = stage
	pass
#func requestResolve(ci, )

func finishResolve(ci: CombatInstance, stage: Stage) -> void:
	cleanupCombatInstance.emit(ci, stage)
	pass

func requestFlee(char : StageChar, ci: CombatInstance) -> bool:
	if(!activeCombatInstance) :
		printerr(char.name, " requestFlee when no activeCombatInstance is set!")
		return false	
	
	
	return true;

func setDeath(char : StageChar, ci: CombatInstance, isDead : bool) -> void:
	if(!activeCombatInstance) :
		printerr(char.name, " setDeath when no activeCombatInstance is set!")
	#activeCombatInstance
	
	pass
