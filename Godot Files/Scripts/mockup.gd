extends Node3D

var version : String
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("O id do GetVersion é: ",await dfproto.BindMethod("GetVersion","dfproto.EmptyMessage","dfproto.StringMessage"))

func _process(delta: float) -> void: 
	if Input.is_action_pressed("Botão teste"):
		print("O id do GetVersion é: ",await dfproto.BindMethod("GetVersion","dfproto.EmptyMessage","dfproto.StringMessage"))
