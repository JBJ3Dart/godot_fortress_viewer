extends Node

var reply_value_size : int
var peer_tcp := StreamPeerTCP.new()

var request_queue := []  # Array [Request Package in Bytes]
var reply_queue := []    # Array [Output Message Object]

var conversation_thread : Thread
var thread_mutex : Mutex
var thread_semaphore : Semaphore
var exit_thread := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#Create a conversation thread
	conversation_thread = Thread.new()
	thread_mutex = Mutex.new()
	thread_semaphore = Semaphore.new()
	conversation_thread.start(_thread_function)
	
	#Make a tcp connection to dfhack port
	var error = peer_tcp.connect_to_host("127.0.0.1",5000)
	if error != OK:
		print("Fail connection !")
	else:
		print("Open connection !")
	
	#Asking for a handshake
	var packed_message = "DFHack?\n".to_ascii_buffer()
	var version := PackedInt32Array([1]).to_byte_array()
	print(version)
	print(packed_message.hex_encode())
	var handshake = packed_message + version
	print(handshake)
	
	peer_tcp.poll()
	error = peer_tcp.put_data(handshake)
	if error != OK:
		print("Error on send the handshake: ", error)
	else:
		print("Success on send the handshake !")
	
	#Listening for the handshake's reply
	peer_tcp.poll()
	var handshake_reply = peer_tcp.get_data(12)
	print("Reply: ",handshake_reply)
	print(handshake_reply[1].get_string_from_ascii())

func _thread_function():
	while true:
		# Wait until posted.
		thread_semaphore.wait() 
		
		# Take the exit status.
		thread_mutex.lock()
		var should_exit = exit_thread 
		thread_mutex.unlock()
		
		#Finish the thread if necessary
		if should_exit:
			break
		
		#Update the tcp connection
		peer_tcp.poll()
		
		#Take request and the reply
		thread_mutex.lock()
		var data = request_queue.pop_front()
		var reply_object = reply_queue.pop_front()
		thread_mutex.unlock()
		
		#Send the request to DFHack
		if data != null:
			var error = peer_tcp.put_data(data)
			if error != OK:
				print("Error on send the message: ", error)
			else:
				print("Success on send the message !")
		
		#Receive the reply bytes and unpack it
		var packed_reply = receive_from_DFHack()
		if reply_object != null:
			reply_object.set_packed_reply(packed_reply)
			reply_object.unpacking()

func _exit_tree():
	# Set exit condition to true.
	thread_mutex.lock()
	exit_thread = true # Protect with Mutex.
	thread_mutex.unlock()

	# Unblock by posting.
	thread_semaphore.post()

	# Wait until it exits.
	conversation_thread.wait_to_finish()



func send_to_DFHack(p_bytes_request: PackedByteArray, p_reply_message_object):
	#Take the queues in the moment
	thread_mutex.lock()
	var current_request_queue = request_queue
	var current_reply_queue = reply_queue
	thread_mutex.unlock()
	
	#Check if a similar request is already on the request queue
	if current_request_queue.has(p_bytes_request):
		#if exits, then return the respective reply object 
		return current_reply_queue[current_request_queue.find(p_bytes_request)]
	
	#if not exist, create a new reply object
	var reply_object = p_reply_message_object.new()
	
	#And append both to the request an reply queues
	thread_mutex.lock()
	request_queue.append(p_bytes_request)
	reply_queue.append(reply_object)
	thread_mutex.unlock()
	
	#Start the conversation thread
	thread_semaphore.post()
	
	#Return the new reply object (only if the request was not on the request queue)
	return reply_object

func receive_from_DFHack() -> PackedByteArray:
	#Verify if the connection exist and is healthy
	print("Connection status: ", peer_tcp.get_status())
	if peer_tcp.get_status() == StreamPeerSocket.Status.STATUS_CONNECTED:
		peer_tcp.poll()
		var reply_size = peer_tcp.get_available_bytes()
		
		#Await for the byts to show up on the tcp socket
		while reply_size == 0:
			print("TENTANDO RECEBER")
			peer_tcp.poll()
			reply_size = peer_tcp.get_available_bytes()
		
		while reply_size > 0:
			var inicial_reply = peer_tcp.get_data(8)
			print("Godot side: ", inicial_reply[0])
			match inicial_reply[0]:
				0:
					print("No problem on the Godot side !")
				_:
					print("Something on the Godot Side went wrong !")
			var reply_info : PackedByteArray = inicial_reply[1]
			print("Reply type: ", reply_info.slice(0,4)," que se traduz para -> ", reply_info.decode_s16(0))
			match reply_info.decode_s16(0):
				Global.RPC_REPLY.RESULT:
					print("DFHack send a reply !")
					print("Bytes' size of value is: ", reply_info.slice(4)," that is translated to -> ", reply_info.slice(4).decode_u32(0))
					reply_value_size = reply_info.slice(4).decode_u32(0)
					var reply_value = peer_tcp.get_data(reply_value_size)
					print("Value's bytes: ", reply_value)
					return reply_value[1]
				Global.RPC_REPLY.FAIL:
					print("DFhack fail to understand your request !")
					return PackedByteArray([])
				Global.RPC_REPLY.TEXT:
					print("DFhack send a text !")
					return PackedByteArray([])
				Global.RPC_REPLY.QUIT:
					print("DFHack close the connection")
					return PackedByteArray([])
	return PackedByteArray([])
