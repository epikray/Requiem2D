extends Resource
class_name ImpactEffect

@export var hitUser : bool
@export var damage : float

func doEffect(context : Ability.Context) -> void:
	var effectTarget = context.target
	if (hitUser) :
		effectTarget = context.user
	print("SimpleImpact applied ", damage, " on ", effectTarget)
	pass

func effect(context : Ability.Context, delta : float) -> void:
	pass
