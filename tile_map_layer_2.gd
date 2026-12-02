extends TileMapLayer

class Room:
	var wallBools: Dictionary
	var pos: Vector2i
	var visited: bool
	
	func _init(x: int, y: int) -> void:
		wallBools = {
			"North": true,
			"East": true,
			"South": true,
			"West": true
			}
		pos = Vector2i(x, y)
		visited = false

func populate() -> Array[Array]:
	var rooms: Array[Array]
	rooms.resize(5)
	for x in range(5):
		rooms[x].resize(4)
		for y in range(4):
			rooms[x][y] =  Room.new(x, y)
	return rooms

func dfs(rooms: Array[Array]) -> void:
	var pos: Vector2i = Vector2i(2,3)
	var stack: Array = []
	rooms[2][3].visited = true
	stack.push_back(rooms[2][3])
	
	while rooms.any(func(x): return x.any(func(y): return not y.visited)):
		var unvisited: Array = []
		var current: Room = rooms[pos.x][pos.y]
		
		if not pos.y == 0 and not rooms[pos.x][pos.y-1].visited:
			#unvisited.append(rooms[pos.x][pos.y-1])
			unvisited.append("North")
		if not pos.x == 4 and not rooms[pos.x+1][pos.y].visited:
			#unvisited.append(rooms[pos.x+1][pos.y])
			unvisited.append("East")
		if not pos.y == 3 and not rooms[pos.x][pos.y+1].visited:
			#unvisited.append(rooms[pos.x][pos.y+1])
			unvisited.append("South")
		if not pos.x == 0 and not rooms[pos.x-1][pos.y].visited:
			#unvisited.append(rooms[pos.x-1][pos.y])
			unvisited.append("West")
		
		var next_room: Room
		if len(unvisited) > 0:
			var direction: String = unvisited.pick_random()
			var oppositeDirection: String
			match direction:
				"North":
					next_room = rooms[pos.x][pos.y-1]
					oppositeDirection = "South"
				"East":
					next_room = rooms[pos.x+1][pos.y]
					oppositeDirection = "West"
				"South":
					next_room = rooms[pos.x][pos.y+1]
					oppositeDirection = "North"
				"West":
					next_room = rooms[pos.x-1][pos.y]
					oppositeDirection = "East"
			current.wallBools[direction] = false
			next_room.wallBools[oppositeDirection] = false
			var coordCombo: String
			if current.pos.x == next_room.pos.x:
				if current.pos.y < next_room.pos.y:
					coordCombo = str(current.pos.x) + str(current.pos.y) + str(next_room.pos.x) + str(next_room.pos.y)
				else:
					coordCombo = str(next_room.pos.x) + str(next_room.pos.y) + str(current.pos.x) + str(current.pos.y)
			elif current.pos.y == next_room.pos.y:
				if current.pos.x < next_room.pos.x:
					coordCombo = str(current.pos.x) + str(current.pos.y) + str(next_room.pos.x) + str(next_room.pos.y)
				else:
					coordCombo = str(next_room.pos.x) + str(next_room.pos.y) + str(current.pos.x) + str(current.pos.y)
			addHall(coordCombo)
			
			stack.push_back(next_room)
			next_room.visited = true
		else:
			next_room = stack.pop_back()
		pos = next_room.pos
	
	
func addHall(coordCombo: String) -> void:
	var hallway: Node = get_node("../Hallways/" + coordCombo)
	hallway.hide()
	hallway.collision_enabled = false
	
func reset_hallways() -> void:
	var hallways: Array = $"../Hallways".get_children()
	for hallway in hallways:
		hallway.show()
		hallway.collision_enabled = true

func _ready():
	var rooms: Array[Array] = populate()
	reset_hallways()
	dfs(rooms)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
