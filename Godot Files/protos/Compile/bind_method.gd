class_name BindMethod
extends RefCounted

enum FIELDS {METHOD = 1, INPUT_MSG, OUTPUT_MSG, PLUGIN}

var id :int= 0b0000

var method : String
var input_msg : String
var output_msg : String
var plugin : String

func _init(p_method:String, p_input_msg:String, p_output_msg:String, p_plugin:String = "") -> void:
	self.method = p_method
	self.input_msg = p_input_msg
	self.output_msg = p_output_msg
	self.plugin = p_plugin

func request() -> PackedByteArray:
	var package = PackedByteArray([])
	
	#Estrutura os bytes do method
	package.append(PBT.make_tag(FIELDS.METHOD,Global.WIRE_TYPES.LENGTH_DELIMITED))
	var method_bytes = self.method.to_ascii_buffer()
	package.append(len(method_bytes))
	package.append_array(method_bytes)
	
	#Estrutura os bytes do input_msg
	package.append(PBT.make_tag(FIELDS.INPUT_MSG,Global.WIRE_TYPES.LENGTH_DELIMITED))
	var input_msg_bytes = self.input_msg.to_ascii_buffer()
	package.append(len(input_msg_bytes))
	package.append_array(input_msg_bytes)
	
	#Estrutura os bytes do output_msg
	package.append(PBT.make_tag(FIELDS.OUTPUT_MSG,Global.WIRE_TYPES.LENGTH_DELIMITED))
	var output_msg_bytes = self.output_msg.to_ascii_buffer()
	package.append(len(output_msg_bytes))
	package.append_array(output_msg_bytes)
	
	#Estrutura os bytes do plugin
	if plugin:
		var plugin_bytes = self.plugin.to_ascii_buffer()
		package.append(len(plugin_bytes))
		package.append_array(plugin_bytes)
		package.append(PBT.make_tag(FIELDS.PLUGIN,Global.WIRE_TYPES.LENGTH_DELIMITED))
	
	print(package.hex_encode())
	
	var header = PackedByteArray([])
	
	header.append_array(PackedInt32Array([id]).to_byte_array())
	header.append_array(PackedInt32Array([len(package)]).to_byte_array())
	print(header.hex_encode())
	
	return header + package
	
	
	
