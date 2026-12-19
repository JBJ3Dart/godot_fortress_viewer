extends Node

#region Encoders:
func make_tag(p_field_number, p_wire_type) -> PackedByteArray:
	return encode_variant((p_field_number << 3) | p_wire_type)

func make_header(p_id: int, p_package: PackedByteArray) -> PackedByteArray:
	var header = PackedByteArray([])
	header.append_array(PackedInt32Array([p_id]).to_byte_array())
	header.append_array(PackedInt32Array([len(p_package)]).to_byte_array())
	print(header.hex_encode())
	return header

func encode_variant(p_variable) -> PackedByteArray:
	var current_part : int
	var final_bytes := PackedByteArray([])
	if typeof(p_variable) == TYPE_BOOL:
		if p_variable:
			final_bytes.append(0)
		else:
			final_bytes.append(1)
	else:
		if p_variable >= 0:
			current_part = p_variable
		else:
			current_part = zigzag(p_variable)
		
		while true:
			if current_part >> 7 > 0:
				var mask_part = current_part & 0b1111111
				mask_part = mask_part | 0b10000000
				final_bytes.append(mask_part)
				current_part = current_part >> 7
			else:
				final_bytes.append(current_part)
				break
	
	return final_bytes

func encode_fixed_length(p_variable) -> PackedByteArray:
	var final_bytes = var_to_bytes(p_variable).slice(4)
	return final_bytes

func variable_to_bytes(p_package, p_field_id, p_field, p_wire_type):
	#Structure the bytes of the message variable.
	p_package.append_array(make_tag(p_field_id,p_wire_type))
	var field_bytes
	match p_wire_type:
		Global.WIRE_TYPES.VARINT:
			field_bytes = encode_variant(p_field)
		Global.WIRE_TYPES.LENGTH_DELIMITED:
			field_bytes = p_field.to_ascii_buffer()
			p_package.append(len(field_bytes))
		_:
			field_bytes = encode_fixed_length(p_field)
	p_package.append_array(field_bytes)

#endregion

#region Decoder:
func unmake_tag(p_int) -> Array:
	var wire_type = p_int & 0b111
	var variable_index = p_int >> 3
	print("Variable_index: ", variable_index)
	return [variable_index,wire_type]

func decode_variant(p_packed_bytes: PackedByteArray) -> int:
	
	return 0

#endregion

func zigzag(p_sint:int) -> int:
	var int_final := 0
	if p_sint < 0:
		int_final = 2 * abs(p_sint) - 1
	else:
		int_final = 2 * p_sint
	
	return int_final

func unzigzag(p_int_final:int) -> int:
	if p_int_final % 2 == 0:
		@warning_ignore("integer_division")
		return p_int_final / 2
	else:
		@warning_ignore("integer_division")
		return -1 * (p_int_final + 1) / 2  


func bytes_to_variable(p_list_variables: Dictionary,p_packed_bytes_array: PackedByteArray):
	if not p_packed_bytes_array.is_empty():
		var bytes_tag = p_packed_bytes_array.slice(0,1)
		p_packed_bytes_array.remove_at(0)
		#print("Os primeiro bytes pego para serem tag é: ", String.num_uint64(bytes_tag[0],2))
		#print("Comparação do byte com o 0b1: ", ((bytes_tag[-1] >> 7) & 0b1 == 1))
		while (bytes_tag[-1] >> 7) & 0b1 == 1:
			var novo_byte = p_packed_bytes_array[0]
			bytes_tag.append(novo_byte)
			p_packed_bytes_array.remove_at(0)
		print("Os bytes pego para serem tag são: ", bytes_tag)


		#var variable_index = decoded_tag[0]
		#var variable = p_list_variables[variable_index]
		#var wire_type = decoded_tag[1]
		#print("A tg decodificada mostra, wire type: ",wire_type, "e variable: ", variable)
		#match wire_type:
			#Global.WIRE_TYPES.VARINT:
				#return 50
			#Global.WIRE_TYPES.LENGTH_DELIMITED:
				#pass
			#_:
				#pass
