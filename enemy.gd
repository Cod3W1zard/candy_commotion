extends CharacterBody2D

enum State { IDLE, CHASE, CIRCLE, TRAP }

@export var tile_map_layer: TileMapLayer
@export var target: Node2D
@export var speed: float = 80.0
@export var repath_interval: float = 0.4
@export var empty_cells_block: bool = true
@export var allow_diagonals: bool = false

@export_group("Ghost")
@export var detect_radius: float = 200.0
@export var lose_radius: float = 320.0
@export var circle_radius: float = 30.0
@export var circle_speed: float = 1.5
@export var circle_time: float = 3.0
@export var trap_trigger_radius: float = 24.0
@export var trap_give_up_time: float = 8.0

const COLLIDABLE_LAYER_NAME := "collidable"
const TRAP_LAYER_NAME := "trap"

var astar := AStarGrid2D.new()
var path: Array[Vector2] = []
var repath_timer: float = 0.0

var state: State = State.IDLE
var state_timer: float = 0.0
var orbit_angle: float = 0.0
var trap_cells: Array[Vector2i] = []
var current_trap: Vector2i


func _ready() -> void:
	if tile_map_layer == null:
		push_error("Ghost: tile_map_layer is not assigned in the Inspector")
		return
	_build_grid()
	_find_traps()
	_find_target()


func _find_target() -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node2D


func _physics_process(delta: float) -> void:
	if tile_map_layer == null:
		return

	if target == null:
		_find_target()
		if target == null:
			return

	var dist := global_position.distance_to(target.global_position)

	match state:
		State.IDLE:
			velocity = Vector2.ZERO
			if dist <= detect_radius:
				state = State.CHASE

		State.CHASE:
			_tick_path(delta, target.global_position)
			if dist > lose_radius:
				path.clear()
				state = State.IDLE
			elif dist <= circle_radius * 1.5:
				state_timer = circle_time
				orbit_angle = (global_position - target.global_position).angle()
				state = State.CIRCLE

		State.CIRCLE:
			orbit_angle += circle_speed * delta
			var spot := target.global_position + Vector2.from_angle(orbit_angle) * circle_radius
			velocity = global_position.direction_to(spot) * speed
			move_and_slide()

			if dist > circle_radius * 3.0:
				state = State.CHASE
			else:
				state_timer -= delta
				if state_timer <= 0.0:
					if trap_cells.is_empty():
						state_timer = circle_time
					else:
						current_trap = _closest_trap_to(target.global_position)
						state_timer = trap_give_up_time
						path.clear()
						state = State.TRAP

		State.TRAP:
			var trap_pos := _cell_to_global(current_trap)
			if target.global_position.distance_to(trap_pos) <= trap_trigger_radius:
				_activate_trap(current_trap)
				state = State.CHASE
			else:
				_tick_path(delta, trap_pos)
				state_timer -= delta
				if state_timer <= 0.0:
					state = State.CHASE


func _build_grid() -> void:
	var rect: Rect2i = tile_map_layer.get_used_rect()

	astar.region = rect
	astar.cell_size = Vector2(tile_map_layer.tile_set.tile_size)
	astar.diagonal_mode = (
		AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES if allow_diagonals
		else AStarGrid2D.DIAGONAL_MODE_NEVER
	)
	astar.update()

	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			var cell := Vector2i(x, y)
			if _is_cell_blocked(cell):
				astar.set_point_solid(cell, true)


func _is_cell_blocked(cell: Vector2i) -> bool:
	var data: TileData = tile_map_layer.get_cell_tile_data(cell)
	if data == null:
		return empty_cells_block
	if not tile_map_layer.tile_set.has_custom_data_layer_by_name(COLLIDABLE_LAYER_NAME):
		return false
	return data.get_custom_data(COLLIDABLE_LAYER_NAME) == true


func refresh_cell(cell: Vector2i) -> void:
	if astar.is_in_boundsv(cell):
		astar.set_point_solid(cell, _is_cell_blocked(cell))


func _find_traps() -> void:
	trap_cells.clear()
	if not tile_map_layer.tile_set.has_custom_data_layer_by_name(TRAP_LAYER_NAME):
		push_warning("TileSet has no '%s' custom data layer" % TRAP_LAYER_NAME)
		return
	for cell in tile_map_layer.get_used_cells():
		var data := tile_map_layer.get_cell_tile_data(cell)
		if data and data.get_custom_data(TRAP_LAYER_NAME) == true:
			trap_cells.append(cell)


func _closest_trap_to(pos: Vector2) -> Vector2i:
	var best := trap_cells[0]
	var best_dist := _cell_to_global(best).distance_to(pos)
	for c in trap_cells:
		var d := _cell_to_global(c).distance_to(pos)
		if d < best_dist:
			best = c
			best_dist = d
	return best


func _activate_trap(cell: Vector2i) -> void:
	pass


func _cell_to_global(cell: Vector2i) -> Vector2:
	return tile_map_layer.to_global(tile_map_layer.map_to_local(cell))


func _tick_path(delta: float, goal: Vector2) -> void:
	repath_timer -= delta
	if repath_timer <= 0.0:
		repath_timer = repath_interval
		_update_path(goal)

	if path.is_empty():
		if global_position.distance_to(goal) > 4.0:
			velocity = global_position.direction_to(goal) * speed
		else:
			velocity = Vector2.ZERO
		move_and_slide()
	else:
		_follow_path(delta)


func _update_path(goal: Vector2) -> void:
	var start_cell: Vector2i = tile_map_layer.local_to_map(
		tile_map_layer.to_local(global_position))
	var end_cell: Vector2i = tile_map_layer.local_to_map(
		tile_map_layer.to_local(goal))

	path.clear()
	if not astar.is_in_boundsv(start_cell) or not astar.is_in_boundsv(end_cell):
		return

	var id_path: Array[Vector2i] = astar.get_id_path(start_cell, end_cell, true)

	for cell in id_path:
		path.append(_cell_to_global(cell))

	if path.size() > 0:
		path.remove_at(0)


func _follow_path(delta: float) -> void:
	while not path.is_empty() and global_position.distance_to(path[0]) < max(2.0, speed * delta):
		path.remove_at(0)

	if path.is_empty():
		velocity = Vector2.ZERO
	else:
		velocity = global_position.direction_to(path[0]) * speed
	move_and_slide()
