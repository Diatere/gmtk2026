extends TileMap

#Code based on: https://github.com/Goldenlion5648/GodotAStarGridDemo/tree/master
@onready var enemyScene = preload("res://Scenes/enemy_base.tscn")
@onready var waveController = $"../Wave Controller"

var astargrid = AStarGrid2D.new()
var path:Array[Vector2]
var canEdit:bool = true

const main_layer = 0
const main_source = 0
const obstacleAtlasCoords = Vector2i(3,0)
const emptyAtlasCoords = Vector2i(2,0)
const gridSize =  Rect2i(0, 0, 13, 10)

const weight = "weight"
const replaceable = "replaceable"

signal WaveStart(path:Array[Vector2])

# Called when the node enters the scene tree for the first time.
func _ready():
	Setup_grid()

func _process(_delta):
	#NOTE - bad implementation, should look for any mouse event then do thing according to button pressed
	if canEdit:
		if Input.is_action_pressed("mouse_left"):
			var mousePos:Vector2 = get_global_mouse_position()
			Try_Set_Cell(local_to_map(mousePos), obstacleAtlasCoords)
		elif Input.is_action_pressed("mouse_right"):
			var mousePos:Vector2 = get_global_mouse_position()
			Try_Set_Cell(local_to_map(mousePos), emptyAtlasCoords)

#Sets the cell at the given coordinates, if that cell is allowed to be overwritten
func Try_Set_Cell(coordinates:Vector2i, newCell:Vector2i):
	#Check if point clicked is within the grid, then if the clicked cell is replacable
	if gridSize.has_point(coordinates):
		if Get_Cell_Replaceable(coordinates):
			set_cell(main_layer, coordinates, main_source, newCell)

#Returns the cell coordinates of a specified position
func Get_Cell_Coords(pos:Vector2) -> Vector2i:
	return Vector2i(1, 1)

func Setup_grid():
	astargrid.region = gridSize
	astargrid.cell_size = Vector2i(64, 64) #Magic number
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.update()

#Calculates best path
func Generate_Path():
	#Get weights
	for cell in get_used_cells(main_layer):
		astargrid.set_point_weight_scale(cell, Get_Cell_Weight(cell))
	#Calculate best path
	var path_grid = astargrid.get_id_path(Vector2i(0,0), Vector2i(gridSize.size.x-1, gridSize.size.y-1))
	for cell in path_grid:
		path.append(to_global(map_to_local(cell)))

func Get_Cell_Replaceable(cellIdx: Vector2i) -> bool:
	return get_cell_tile_data(main_layer, cellIdx).get_custom_data(replaceable)

func Get_Cell_Weight(cellIdx: Vector2i) -> int:
	return get_cell_tile_data(main_layer, cellIdx).get_custom_data(weight)

func _on_button_pressed():
	canEdit = false
	Generate_Path()
	emit_signal("WaveStart", path)
