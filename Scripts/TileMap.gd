extends TileMap

#Code based on: https://github.com/Goldenlion5648/GodotAStarGridDemo/tree/master
@onready var enemyScene = preload("res://Scenes/enemy_base.tscn")
@onready var towerScene = preload("res://Scenes/tower_base.tscn")
@onready var waveController = $"../Wave Controller"
@onready var bloodLabel = $Blood

var blood = 100
var astargrid = AStarGrid2D.new()
var path:Array[Vector2]
var canEdit:bool = true
var selectedAtlasCoords:Vector2i = emptyAtlasCoords

const main_layer = 0
const main_source = 0
const emptyAtlasCoords = Vector2i(2,0)
const towerWeakAtlasCoords = Vector2i(1,1)
const towerMedAtlasCoords = Vector2i(3,0)
const towerStrongAtlasCoords = Vector2i(1,0)
const tempTileCoords = Vector2i(999, 999)
const gridRect = Rect2i(0, 0, 13, 10)
const selectRect = Rect2i(14,4, 3,2)

const dataWeight = "weight"
const dataReplaceable = "replaceable"
const dataCost = "cost"
const dataHealth = "health"

signal WaveStart(path:Array[Vector2])

# Called when the node enters the scene tree for the first time.
func _ready():
	Setup_Grid()
	Update_Blood_Label()

func _process(_delta):
	#NOTE - bad implementation, should look for any mouse event then do thing according to button pressed
	if canEdit:
		if Input.is_action_pressed("mouse_left"):
			var mousePos:Vector2 = get_global_mouse_position()
			Handle_Cell_Click(local_to_map(mousePos), selectedAtlasCoords)
		elif Input.is_action_pressed("mouse_right"):
			var mousePos:Vector2 = get_global_mouse_position()
			Handle_Cell_Click(local_to_map(mousePos), emptyAtlasCoords)

#Sets the cell at the given coordinates, if that cell is allowed to be overwritten
#Also changes the seletected cell if that rect is clicked
func Handle_Cell_Click(coordinates:Vector2i, newCell:Vector2i):
	#Check if point clicked is within the grid + a different cell
	var oldCell = get_cell_atlas_coords(main_layer, coordinates)
	if gridRect.has_point(coordinates) && oldCell != newCell:
		#Check if cell can be replaced + afforded
		if Get_Cell_Data(coordinates, dataReplaceable) && blood >= Get_Atlas_Data(newCell, dataCost):
			Calculate_Blood(coordinates, newCell)
			set_cell(main_layer, coordinates, main_source, newCell)
	#Check if point clicked is within the selection area
	elif selectRect.has_point(coordinates):
		selectedAtlasCoords = oldCell

#Returns the cost of the new cell - the refund from the old cell
#Also updates the label
func Calculate_Blood(oldCell:Vector2i, newCell:Vector2i):
	blood -= Get_Atlas_Data(newCell, dataCost)
	blood += Get_Cell_Data(oldCell, dataCost)
	Update_Blood_Label()

#Updates the blood label
func Update_Blood_Label():
	bloodLabel.text = "Blood: " + str(blood)

func Setup_Grid():
	astargrid.region = gridRect
	astargrid.cell_size = Vector2i(64, 64) #Magic number
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astargrid.update()

#Calculates best path
func Generate_Path():
	#Get weights
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			astargrid.set_point_weight_scale(cell, Get_Cell_Data(cell, dataWeight))
	#Calculate best path
	var path_grid = astargrid.get_id_path(Vector2i(0,0), Vector2i(gridRect.size.x-1, gridRect.size.y-1))
	for cell in path_grid:
		path.append(to_global(map_to_local(cell)))

#Places appropriate towers on each tile
func Place_Towers():
	#Get weights
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			#Spawn tower depending on cell type
				#NOTE - currently just spawns base tower, but adjusts their health val
			var cellType = get_cell_atlas_coords(main_layer, cell)
			if cellType == towerWeakAtlasCoords || cellType == towerMedAtlasCoords || cellType == towerStrongAtlasCoords:
				var tower = towerScene.instantiate()
				tower.health = Get_Atlas_Data(cellType, dataHealth)
				tower.position = map_to_local(cell)
				add_sibling(tower)

#Gets specified custom data from cell on the grid
func Get_Cell_Data(cellIdx: Vector2i, data:String):
	return get_cell_tile_data(main_layer, cellIdx).get_custom_data(data)

#Gets specified custom data from cell on the atlas
func Get_Atlas_Data(atlasIdx: Vector2i, data:String):
	#Create a temporary tile to be read from
		#They're calling it the worst solution ever written
	set_cell(main_layer, tempTileCoords, main_source, atlasIdx)
	var cellData = Get_Cell_Data(tempTileCoords, data)
	erase_cell(main_layer, tempTileCoords)
	return cellData

func _on_button_pressed():
	canEdit = false
	Generate_Path()
	Place_Towers()
	emit_signal("WaveStart", path)
