extends Node3D

var version : String
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	version = dfproto.GetVersion()
	print(version)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
