class_name ActionFX
extends Node2D

@export var actionFXs : Array[FXBlock]

@export var target : Node2D

# Can be name, the hope this is just a reference
var nonDoneBlocks : Array[FXBlock] 

# This thing is stated. It can be in the state:
# Ready, WindUp, Action, CoolDown, Done (possibly <=> Ready)
# Along with a secondary state, Running and Paused
# Should be self-explanitory what these states mean

# Signals when all FXBlocks have signaled done or 
# when this has finished stopping all non-done actions.
signal done

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	for block in actionFXs:
		block.done.connect(_regDone)
	pass # Replace with function body.

func play() -> void:
	_startBlocks(actionFXs)
	pass
	
func queueCancel() -> void:
	for block in nonDoneBlocks:
		block.stop()
		
	nonDoneBlocks.clear()
	done.emit()
	pass

func _startBlocks(blocks : Array[FXBlock]) -> bool:
	if(blocks.is_empty()):
		return false
		
	for block in blocks:
		block.start();
		
		nonDoneBlocks.append(block)
	
	return true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_vfx_parent_do_hit() -> void:
	# TODO: Play a hit vfx
	pass # Replace with function body.

func _regDone(block: FXBlock):
	nonDoneBlocks.erase(block)
	pass
