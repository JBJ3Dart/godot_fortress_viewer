extends Node

enum WIRE_TYPES {VARINT,BIT_64,LENGTH_DELIMITED,BIT_32=5}
#Varint (0): Used for encoding integers (int32, int64, uint32, uint64, sint32, sint64), booleans (bool), and enumerations (enum)
#64-bit (1): Used for fixed-length 64-bit data types such as fixed64, sfixed64, and double.
#Length-delimited (2): Used for strings, byte arrays, embedded messages, and packed repeated fields.
#Groups (3, 4): Were used for groups, but now deprecated.
#32-bit (5): Used for fixed-length 32-bit data types such as fixed32, sfixed32, and float. 

enum VARIABLE_TYPES {INT_32, INT_64, UINT_32, UINT_64, SINT_32, SINT_64, BOOL, ENUM, FIXED_32, 
					 SFIXED_32, FIXED_64, SFIXE_D64, DOUBLE, FLOAT, STRING, BYTES, EMBEDDED_MESSAGES,
					 PACKED_REPEADTED_FIELDS}

enum RPC_REPLY {RESULT = -1, FAIL = -2, TEXT = -3, QUIT = -4}
