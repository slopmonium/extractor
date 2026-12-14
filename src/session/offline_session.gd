class_name OfflineSession
extends Session
## A match with only this machine in it: solo play, and the only kind of
## match on the web, where there is no UDP for ENet and no Steam.


func start() -> Error:
	_use_peer(OfflineMultiplayerPeer.new())
	_enter()
	return OK


func describe() -> String:
	return "solo"
