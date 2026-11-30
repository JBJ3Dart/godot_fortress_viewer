extends Node

func make_tag(p_field_number, p_wire_type) -> int:
	return (p_field_number << 3) | p_wire_type

func read_sint(p_int_final):
	print("O int ",p_int_final," significa ",unzigzag(p_int_final), " no formato sint!")

func write_sint(p_sint):
	print("O sint ",p_sint," significa ",zigzag(p_sint), " no formato int!")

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
