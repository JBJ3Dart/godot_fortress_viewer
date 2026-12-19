extends Node

var id_list := {
	"BindMethod" : 0
}

func BindMethod(p_method:String, p_input_msg:String, p_output_msg:String, p_plugin:String = "") -> int:
	var request = CoreBindRequest.new(p_method,p_input_msg,p_output_msg,p_plugin).packing()
	var header = PBT.make_header(id_list["BindMethod"],request)
	TcpManager.send_to_DFHack(header + request)
	var reply = CoreBindReply.new((TcpManager.receive_from_DFHack())).unpacking()
	return reply

func GetVersion() -> String:
	return "Buscando versão"
