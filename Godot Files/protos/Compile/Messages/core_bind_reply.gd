class_name CoreBindReply
extends RefCounted

enum FIELDS {ASSIGNED_ID = 1}

var packed_reply: PackedByteArray

var assigned_id: int  #int32

var list_variables := {
	FIELDS.ASSIGNED_ID : "assigned_id"
}

func _init(p_packed_reply:PackedByteArray = []) -> void:
	self.packed_reply = p_packed_reply

func unpacking() -> int:
	print("O pacote recebido pra desenpacotar foi: ", self.packed_reply)
	var unpacked_value = PBT.bytes_to_variable(list_variables, self.packed_reply)
	if unpacked_value:
		return PBT.bytes_to_variable(list_variables, self.packed_reply)
	else:
		return 255
