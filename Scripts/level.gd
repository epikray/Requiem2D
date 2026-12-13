class_name Level2D
extends Node2D

## Level is the collection of entities, field terrain and stages.
## It's Levels job to orchestrate entities between Stage transtions and Level transitions.
##

# Im acting as if we may need more than one stage but its probably not gonna happen
@export var stage : Stage 

# TODO: Level shouldn't need a direct dependence on Camera. Call camera lightly and refactor later
@export var camera : CameraCtrl
var player : CharacterBody2D
var playerActiveInStage : bool = false 

var entitesNode : Node2D
var terrainNode : Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	entitesNode = get_child(0)
	if entitesNode.name != "Entities":
		printerr("Didn't find node 'Entities' at idx 0, found: ", entitesNode.name)
		return
	terrainNode = get_child(1)
	if terrainNode.name != "Terrain":
		printerr("Didn't find node 'Terrain' at idx 1, found: ", terrainNode.name)
		return
	Global.combatService.newCombatInstance.connect(_on_newCombatInstance)
	Global.combatService.combatResolve.connect(_on_resovle_battle)
	Global.combatService.cleanupCombatInstance.connect(_on_cleanupCombatInstance)
	player = Global.get_player_field();
	if (!player):
		printerr("Could not find Player using Global.get_player_field()")
	player = entitesNode.find_child("TestHero")
	enable_field()
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
# Later we can make the enable_X() members more interesting to do field and stage parallel processes
# Hide stage and focus view on the player
func enable_field() -> void: 
	entitesNode.process_mode = Node.PROCESS_MODE_INHERIT
	entitesNode.visible = true;
	terrainNode.process_mode = Node.PROCESS_MODE_INHERIT
	terrainNode.visible = true;
	stage.set_primary(false)
	pass

# Hide field and focus view on the center of the stage.
func enable_stage() -> void:
	entitesNode.process_mode = Node.PROCESS_MODE_DISABLED
	entitesNode.visible = false;
	terrainNode.process_mode = Node.PROCESS_MODE_DISABLED
	terrainNode.visible = false;
	stage.set_primary(true)
	pass

func _on_newCombatInstance(combatInstance: CombatService.CombatInstance) -> void:
	print("NewCombatInstance")
	print("players:", combatInstance.players, "enemies: ", combatInstance.enemies)
	combatInstance.phase = CombatService.Phase.PREP
	Global.screenEffectService.curtainDown.call_deferred()
	await Global.screenEffectService.curtainFullyDown
	# TODO: Camera needs to know go to stage origin
	camera.focusTarget = stage
	
	stage.init_battle(combatInstance)
	Global.combatService.registerCombatInstance(combatInstance, stage)
	Global.hud.setHUD(MainHud.HUD.combat)
	enable_stage()
	
	Global.screenEffectService.curtainUp()
	await Global.screenEffectService.curtainFullyUp
	stage.start_battle(combatInstance)
	pass

func _on_resovle_battle(combatInstance: CombatService.CombatInstance, resolution: CombatService.Resolution) -> void:
	## Handle game logic of resolving combat. 
	print("Combat has resolved. ", CombatService.Resolution.keys()[resolution])
	stage.resolve_battle(combatInstance, resolution)
	
	pass # Replace with function body.
	
func _on_cleanupCombatInstance(combatInstance: CombatService.CombatInstance, stage: Stage) -> void:
	print("CleanupCombatInstance")
	print("Stage: ", stage, " asked to cleanup: ")
	Global.screenEffectService.curtainDown.call_deferred()
	await Global.screenEffectService.curtainFullyDown
	
	stage.cleanup()
	camera.focusTarget = player
	Global.hud.setHUD(MainHud.HUD.field)
	enable_field()
	
	Global.screenEffectService.curtainUp()
	await Global.screenEffectService.curtainFullyUp
	
	pass
