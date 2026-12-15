extends PersistenceSync
class_name TransformPersistenceSync

@onready var parent : Node3D = $".."

func upload() -> void:
	sync_data["position"] = parent.global_position
	sync_data["rotation"] = parent.global_rotation

func _ready() -> void:
	
	print(PersistenceManager.state)
	print(get_path())
	print("ABCD: ",PersistenceManager.state.has(self.get_path()))
	#print(PersistenceManager.state[get_path()])
	
	if not PersistenceManager.has(self):
		
		PersistenceManager.register(self,sync_data)
		
		
		sync_data["position"] = parent.global_position
		sync_data["rotation"] = parent.global_rotation
	else:
		
		sync_data = PersistenceManager.get_ref(self)
		
		parent.global_position = sync_data["position"]
		parent.global_rotation = sync_data["rotation"]
	
	PersistenceManager.on_save_state.connect(upload)
	
