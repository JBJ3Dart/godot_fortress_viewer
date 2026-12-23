class_name CoreBindReply
extends Message

signal done

enum FIELDS {ASSIGNED_ID = 1}

var packed_reply: PackedByteArray

var assigned_id: int  #int32

var list_variables := {
	FIELDS.ASSIGNED_ID : "assigned_id"
}

func set_variables(p_assigned_id:int) -> void:
	self.assigned_id = p_assigned_id

func set_packed_reply(p_packed_reply:PackedByteArray) -> void:
	self.packed_reply = p_packed_reply

func unpacking():
	print("O pacote recebido pra desenpacotar foi: ", self.packed_reply)
	var unpacked_value_list: Dictionary = PBT.bytes_to_variables(self.packed_reply,TYPE_INT)
	if not unpacked_value_list.is_empty():
		for variable_index in unpacked_value_list.keys():
			self.set(list_variables[variable_index],unpacked_value_list[variable_index])
	emit_signal("done")
