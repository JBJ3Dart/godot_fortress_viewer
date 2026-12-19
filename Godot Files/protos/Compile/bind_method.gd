class_name BindMethod
extends RefCounted

enum FIELDS {METHOD = 1, INPUT_MSG, OUTPUT_MSG, PLUGIN}

var id :int= 0b0000

var method : String
var input_msg : String
var output_msg : String
var plugin : String

var list_variables := {
	FIELDS.METHOD : "method",
	FIELDS.INPUT_MSG : "input_msg",
	FIELDS.OUTPUT_MSG : "output_msg",
	FIELDS.PLUGIN : "plugin",
	
}

func _init(p_method:String, p_input_msg:String, p_output_msg:String, p_plugin:String = "") -> void:
	self.method = p_method
	self.input_msg = p_input_msg
	self.output_msg = p_output_msg
	self.plugin = p_plugin

func request() -> PackedByteArray:
	var package = PackedByteArray([])
	
	#Structure the bytes of method
	PBT.variable_to_bytes(package,FIELDS.METHOD,self.method,Global.WIRE_TYPES.LENGTH_DELIMITED)
	
	#Structure the bytes of input_msg
	PBT.variable_to_bytes(package,FIELDS.INPUT_MSG,self.input_msg,Global.WIRE_TYPES.LENGTH_DELIMITED)
	
	#Structure the bytes of output_msg
	PBT.variable_to_bytes(package,FIELDS.OUTPUT_MSG,self.output_msg,Global.WIRE_TYPES.LENGTH_DELIMITED)
	
	#Structure the bytes of plugin
	if plugin:
		PBT.variable_to_bytes(package,FIELDS.PLUGIN,self.plugin,Global.WIRE_TYPES.LENGTH_DELIMITED)
	
	print(package.hex_encode())
	
	var header = PackedByteArray([])
	
	header.append_array(PackedInt32Array([id]).to_byte_array())
	header.append_array(PackedInt32Array([len(package)]).to_byte_array())
	print(header.hex_encode())
	
	return header + package
