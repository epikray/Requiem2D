extends RefCounted
class_name CharData

var char_name : String
# At this point we should be dealing with instantiated Abilities
var health : int
var stamina : int
var strength : int
var magic : int

var _def_actions : Dictionary[int, Ability]
var _spec_actions : Array[Ability]

func dupe_def_actions() -> Dictionary[int, Ability] :
	var duped_def_ations : Dictionary[int, Ability]
	for key in _def_actions:
		duped_def_ations[key] = _def_actions[key].duplicate()
	return duped_def_ations

func dupe_spec_actions() -> Array[Ability] :
	var duped_spec_ations : Array[Ability]
	for abl in _spec_actions:
		duped_spec_ations.append(abl.duplicate())
	return duped_spec_ations
