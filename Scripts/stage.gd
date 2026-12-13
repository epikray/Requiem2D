class_name Stage
extends Node2D

# This might remain a terrain. Untill world state can change tiles or tiles layers, scary...
@export var terrain : Node2D

# TODO: Future entity controller or something
@export var entities : Node2D
@export var camera : CameraCtrl
@export var selMark : SelectionMarker

var combatInstance : CombatService.CombatInstance

# TEMP
@export var debugLabel : Label

signal resovle_battle

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.hud.combatHUD.stage = self
	if(debugLabel): debugLabel.text = ""
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func cleanup() -> void:
	combatInstance = null
	Global.combatService.combatResolve.disconnect(resolve_battle)
	pass
	
func set_primary(enabled: bool) -> void:
	visible = enabled
#	camera.enabled = enabled
	if enabled:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
	pass

# Entry point from outside
func init_battle(ci : CombatService.CombatInstance) -> void:
#	Global.combatService.combatResolve.connect(resolve_battle)
	combatInstance = ci
	#ci.players, ci.enemies
	for player_char in ci.players:
		entities.add_child(player_char)
		player_char.my_team = ci.players
		player_char.enemy_team = ci.enemies
		player_char.position.x -= 10
	
	for enemy_char in ci.enemies:
		entities.add_child(enemy_char)
		enemy_char.my_team = ci.enemies
		enemy_char.enemy_team = ci.players
		enemy_char.position.x += 10
	pass
	
func start_battle(ci : CombatService.CombatInstance) -> void: 
	# This is when characters are allowed to act
	ci.phase = CombatService.Phase.ACTIVE
	pass
	
func resolve_battle(ci : CombatService.CombatInstance, res : CombatService.Resolution) -> void:
	if(debugLabel): debugLabel.text = CombatService.Resolution.keys()[res]
	ci.phase = CombatService.Phase.RESOLVE
	Global.combatService.finishResolve(ci, self)
	pass
	
#func _resolve_battle_flee() -> void:
	#Global.combatService.
	#resovle_battle.emit()
	#pass
	
#func _connect_schar_signals(schar: StageChar) -> void:
	#schar.request_resolve_battle.connect(_resolve_battle_flee)
	#pass
