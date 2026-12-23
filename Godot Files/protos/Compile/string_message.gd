class_name StringMessage
extends Message

enum FIELDS {VALUE = 1}

var value : String

func set_variables(p_value:String) -> void:
	self.value = p_value

func packing() -> PackedByteArray:
	var package = PackedByteArray([])
	
	PBT.variable_to_bytes(package,FIELDS.VALUE,self.value,Global.WIRE_TYPES.LENGTH_DELIMITED)
	
	return package

func unpacking() -> String:
	return ""
