extends Node

const PORT = 7777
const LEVEL_PATH = "res://level.tscn"  

func _ready():
	multiplayer.connected_to_server.connect(_on_connected)

func host():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	get_tree().change_scene_to_file(LEVEL_PATH)

func join(ip: String):
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, PORT)
	multiplayer.multiplayer_peer = peer
	# we wait for connected_to_server before loading the level

func _on_connected():
	get_tree().change_scene_to_file(LEVEL_PATH)
