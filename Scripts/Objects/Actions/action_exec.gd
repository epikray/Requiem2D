class_name ActionExec
extends Node2D

@export var duration : float
@export var initEffect : Resource
@export var executeEffect : Resource
@export var resolveEffect : Resource

var currContext : Ability.Context
var durrLeft : float

func _ready() -> void:
	pass
	
func _process(delta: float) -> void:
	if (!currContext) : pass
	durrLeft -= delta
	
	pass
	
func init(context : Ability.Context) -> void:
	currContext = context
	durrLeft = duration
	if(initEffect): initEffect.doEffect(currContext)
	pass
	
func execute(delta: float) -> void:
	# doEffect() is a single call, effect() is an over time call
	if(executeEffect): executeEffect.effect(currContext, delta)
	pass

func resolve() -> void:
	if(resolveEffect): resolveEffect.doEffect(currContext)
	currContext = null
	pass
