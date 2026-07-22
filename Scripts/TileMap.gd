extends TileMap

#Code based on: https://github.com/Goldenlion5648/GodotAStarGridDemo/tree/master

var astargrid = AStarGrid2D.new()
const main_layer = 0
const main_source = 0
const path_taken_atlas_coords = Vector2i(0, 0)

const is_solid = "is_solid"
const weight = "weight"

signal PathMade(path:Array[Vector2])

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setup_grid()
	Generate_Path()

func setup_grid():
	astargrid.region = Rect2i(0, 0, 18, 10) #Magic number
	astargrid.cell_size = Vector2i(64, 64) #Magic number
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astargrid.update()
	for cell in get_used_cells(main_layer):
		#prints(cell, is_spot_solid(cell))
		astargrid.set_point_solid(cell, is_spot_solid(cell))
		astargrid.set_point_weight_scale(cell, get_cell_weight(cell))

#Generates actual positions of path & emit as signal
func Generate_Path():
	var path_grid = astargrid.get_id_path(Vector2i(0,0), Vector2i(17, 9)) #Magic numbers
	var path:Array[Vector2]
	for cell in path_grid:
		path.append(to_global(map_to_local(cell)))
	emit_signal("PathMade", path)

func is_spot_solid(spot_to_check: Vector2i) -> bool:
	return get_cell_tile_data(main_layer, spot_to_check).get_custom_data(is_solid)

func get_cell_weight(cellIdx: Vector2i) -> int:
	return get_cell_tile_data(main_layer, cellIdx).get_custom_data(weight)
