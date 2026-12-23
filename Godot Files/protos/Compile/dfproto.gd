extends Node

@onready var tcpManager = get_node("/root/TcpManager")
@onready var pbt = get_node("/root/PBT")

var id_list := {
	"BindMethod" : 0
}

func BindMethod(p_method:String, p_input_msg:String, p_output_msg:String, p_plugin:String = ""):
	var request = CoreBindRequest.new()
	request.set_variables(p_method,p_input_msg,p_output_msg,p_plugin)
	var bytes_request = request.packing()
	var header = pbt.make_header(id_list["BindMethod"],bytes_request)
	var reply = tcpManager.send_to_DFHack(header + bytes_request,CoreBindReply)
	await reply.done
	return reply.assigned_id

func GetVersion() -> String:
	return "Buscando versão"
