class_name ActionExec
extends Node2D

@onready var initEffect : Resource
@onready var executeEffect : Resource
@onready var resolveEffect : Resource

func _ready() -> void:
	pass
	
func _process(delta: float) -> void:
	pass
	
func init() -> void:
	if(initEffect): initEffect.doEffect()
	pass
	
func execute(delta: float) -> void:
	pass

func resolve() -> void:
	pass
