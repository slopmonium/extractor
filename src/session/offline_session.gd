class_name OfflineSession
extends Session
## A match with only this machine in it. Used on the web, where there is no
## UDP for ENet, and on desktop when no network option is given.


func start() -> Error:
	_use_peer(OfflineMultiplayerPeer.new())
	peer_joined.emit(local_peer_id())
	return OK


func describe() -> String:
	return "offline"
