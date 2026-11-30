extends TileMapLayer

class Room:
	var wallBools: Dictionary
	var pos: Vector2
	
	func _init(x: int, y: int) -> void:
		wallBools = {
			"North": false,
			"East": false,
			"South": false,
			"West": false
			}
		pos = Vector2(x, y)

func populate() -> Array[Array]:
	var rooms: Array[Array]
	rooms.resize(5)
	for x in range(5):
		rooms[x].resize(4)
		for y in range(4):
			rooms[x][y] =  Room.new(x, y)
	return rooms

func dfs(rooms: Array[Array]) -> void:
	pass

func visualHalls(rooms) -> void:
	pass

func _ready():
	var rooms: Array[Array] = populate()
	dfs(rooms)
	visualHalls(rooms)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
