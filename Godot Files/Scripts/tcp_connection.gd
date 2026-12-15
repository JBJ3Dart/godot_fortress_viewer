extends Node

enum STATES {IDLE, SPEAKING, LISTENING, THINKING}
var state := STATES.IDLE
var reply_value_size : int
var peer_tcp := StreamPeerTCP.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Make a tcp connection to dfhack port
	var error = peer_tcp.connect_to_host("127.0.0.1",5000)
	if error != OK:
		print("Conexão falhou !")
	else:
		print("Conexão aberta !")
	
	#Asking for a handshake
	change_state_to(STATES.SPEAKING)
	var packed_message = "DFHack?\n".to_ascii_buffer()
	var versão := PackedInt32Array([1]).to_byte_array()
	print(versão)
	print(packed_message.hex_encode())
	var enviar = packed_message + versão
	print(enviar)
	
	peer_tcp.poll()
	error = peer_tcp.put_data(enviar)
	if error != OK:
		print("Erro no envio: ", error)
	else:
		print("Mensagem eviada com sucesso !")
	change_state_to(STATES.LISTENING)
	
	#Listening for the handshake's reply
	peer_tcp.poll()
	var resposta = peer_tcp.get_data(12)
	print("Resposta: ",resposta)
	print(resposta[1].get_string_from_ascii())
	
	peer_tcp.poll()
	change_state_to(STATES.SPEAKING)
	var pedido = BindMethod.new("GetVersion","dfproto.EmptyMessage","dfproto.StringMessage")
	print(pedido.request())
	error = peer_tcp.put_data(pedido.request())
	if error != OK:
		print("Erro no envio: ", error)
	else:
		print("Mensagem eviada com sucesso !")
	change_state_to(STATES.LISTENING)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	peer_tcp.poll()
	if state == STATES.LISTENING:
		var tamanho_resposta = peer_tcp.get_available_bytes()
		if tamanho_resposta > 0: 
			var resposta_inicial = peer_tcp.get_data(8)
			print("Godot side: ", resposta_inicial[0])
			match resposta_inicial[0]:
				0:
					print("Yeyyyy")
				_:
					print("Alguma coisa deu errado")
			var reply_info : PackedByteArray = resposta_inicial[1]
			print("Reply type: ", reply_info.slice(0,4)," que se traduz para -> ", reply_info.decode_s16(0))
			match reply_info.decode_s16(0):
				Global.RPC_REPLY.RESULT:
					print("DFHack mandou uma resposta !")
					self.state = STATES.THINKING
					print("Tamanho de bytes do valor: ", reply_info.slice(4)," que se traduz para -> ", reply_info.slice(4).decode_u16(0))
					reply_value_size = reply_info.slice(4).decode_u16(0)
				Global.RPC_REPLY.FAIL:
					print("DFhack fail to understand your request !")
				Global.RPC_REPLY.TEXT:
					print("DFhack mandou um texto !")
				Global.RPC_REPLY.QUIT:
					print("DFHack fechou a conexão")
	elif state == STATES.THINKING:
		var reply_value = peer_tcp.get_data(reply_value_size)
		print("Valor em bytes: ", reply_value)

func change_state_to(p_new_state:STATES) -> void:
	self.state = p_new_state
