class_name CharDataServer
extends Node

## This class *can* (im not sure if it works perfectly) be the root for our Character Node.
## 

# Incase of *something* i geuss
class MetaCharData:
	# We have an issue where with this scheme we want the 'data' across users to be the same.
	# But in the data are instances that need to be duplicated per node, our abilities can't be 'aperticular'.
	# A user needs a way to request the abilities. And then use it's own copy of them.
	var data : CharData
	var users : Array[Node]

var clientLookup : Dictionary[String, MetaCharData]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_physical_key_pressed(Key.KEY_L):
		# Check CharData users
		for client in clientLookup:
			var cd = clientLookup[client]
			var cd_users = cd.data.char_name + ": "
			for node in cd.users:
				if node == null:
					continue
				cd_users += node.name + ", "
			pass
			print(cd_users)
	pass

func requestRead(clientName: String) -> CharData:
	if clientLookup.has(clientName):
		return clientLookup[clientName].data
	return null	
	

func request(data: CharDataRes, clientName: String, clientNode: Node) -> CharData:
	if clientLookup.has(clientName):
		var dataInstance = clientLookup[clientName]
		dataInstance.users.append(clientNode)
		return dataInstance.data
	
	var dataInstance = MetaCharData.new()
	dataInstance.data = data._create_chardata()
	dataInstance.users.append(clientNode)
	clientLookup.set(clientName, dataInstance)
	return dataInstance.data
	
func release(clientName: String, clientNode: Node) -> void:
	if clientLookup.has(clientName):
		var users = clientLookup[clientName].users
		users.erase(clientNode)
		
		print("Released user: Client Node: ", clientNode.name, "Client Name:", clientName)
	pass
