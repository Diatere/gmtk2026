extends TileMap

#Code based on: https://github.com/Goldenlion5648/GodotAStarGridDemo/tree/master
@onready var castleScene = preload("res://Scenes/Towers/castle.tscn")
@onready var towerDisplayScene = preload("res://Scenes/tower_selection_display.tscn")
@onready var waveController = $"../Wave Controller"
@onready var bloodLabel = $Blood
@onready var descriptionLabel = $Description
@onready var waveStartButton = $"../WaveStartButton"

var blood = 100
var displayedBlood = blood
var astargrid = AStarGrid2D.new()
var path:Array[Vector2]
var canEdit:bool = true
var selectedAtlasCoords:Vector2i = emptyAtlasCoords
var spawnTileCoords:Vector2i
var castleTileCoords:Vector2i

const main_layer = 0
const main_source = 0
const emptyAtlasCoords = Vector2i(2,0)
const tempTileCoords = Vector2i(999, 999)
const spawnTileAtlasCoords = Vector2i(1,0) #TODO - Change this to instead be based on tilegrid
const castleTileAtlasCoords = Vector2i(3, 0) #TODO - Change this to instead be based on tilegrid
const gridRect = Rect2i(0, 0, 27, 20)
const selectRect = Rect2i(31,8,2,2)
const baseDescription = "Click a tower above to select it, then click on the board to place it."
const dayDescription = "Survive until night!"

const dataWeight = "weight"
const dataReplaceable = "replaceable"
const dataCost = "cost"
const dataTowerPath = "towerPath"
const dataDescription = "description"
const dataBreakAtlasCoords = "breakAtlasCoords"

signal LoadEnemies(path:Array[Vector2])

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.AddBlood.connect(Add_Blood)
	SignalBus.WaveOver.connect(Wave_Over)
	descriptionLabel.text = baseDescription
	#Setup stuff
	Setup_Grid()
	Generate_Path() #Called to get positions of castle+spawn
	Place_Persistent_Towers()
	Update_Blood_Label()

func _process(_delta):
	#NOTE - bad implementation, should look for any mouse event then do thing according to button pressed
	#Check for mouse input
	if canEdit:
		var mousePos:Vector2 = local_to_map(get_global_mouse_position())
		if selectRect.has_point(mousePos):
			Set_Description(get_cell_atlas_coords(main_layer, mousePos))
		elif descriptionLabel.text != baseDescription:
			descriptionLabel.text = baseDescription
		if Input.is_action_pressed("mouse_left"):
			Handle_Cell_Click(mousePos, selectedAtlasCoords)
		elif Input.is_action_pressed("mouse_right"):
			Handle_Cell_Click(mousePos, emptyAtlasCoords)
	#Update blood label
	if displayedBlood != blood:
		var diff = blood-displayedBlood
		@warning_ignore("integer_division")
		displayedBlood += diff/5
		if abs(diff) < 5:
			displayedBlood += diff
		Update_Blood_Label()

func Set_Description(atlasIdx:Vector2i):
	descriptionLabel.text = "Cost: " + str(Get_Atlas_Data(atlasIdx, dataCost)) + "\n" + str(Get_Atlas_Data(atlasIdx, dataDescription))
	#descriptionLabel.text = Get_Cell_Data(local_to_map(mousePos), dataDescription)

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

#Updates the blood label
func Update_Blood_Label():
	bloodLabel.text = "Blood: " + str(displayedBlood)

#Creates the grid which is used for pathfinding
func Setup_Grid():
	astargrid.region = gridRect
	astargrid.cell_size = Vector2i(64, 64) #Magic number
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astargrid.update()

#Places towers which persist between rounds, as well as Tower displays
func Place_Persistent_Towers():
	#Place castle
	var castle = castleScene.instantiate()
	castle.position = map_to_local(castleTileCoords)
	add_sibling.call_deferred(castle)
	#Place tower displays
	#Iterate through selectRect
	for x in selectRect.size.x:
		for y in selectRect.size.y:
			var cell = selectRect.position + Vector2i(x, y)
			var towerPath = Get_Cell_Data(cell, dataTowerPath)
			var towerDisplay = towerDisplayScene.instantiate()
			towerDisplay.Load_And_Display(map_to_local(cell), load(towerPath))
			add_sibling.call_deferred(towerDisplay)

#Calculates best path
func Generate_Path():
	#Clear existing path
	path.clear()
	#Get weights
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			astargrid.set_point_weight_scale(cell, Get_Cell_Data(cell, dataWeight))
			#Check for + place spawn/castle
			var atlasCoords = get_cell_atlas_coords(main_layer, cell)
			if atlasCoords == spawnTileAtlasCoords:
				spawnTileCoords = cell
			elif atlasCoords == castleTileAtlasCoords:
				castleTileCoords = cell
	#Calculate best path
	var path_grid = astargrid.get_id_path(spawnTileCoords,castleTileCoords)
	for cell in path_grid:
		path.append(to_global(map_to_local(cell)))

#Places appropriate towers on each tile
func Place_Towers():
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			#Spawn tower depending on cell type
			var towerPath:String = Get_Cell_Data(cell, dataTowerPath)
			if !towerPath.is_empty():
				var tower = load(towerPath).instantiate()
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
	visible = false
	waveStartButton.disabled = true
	descriptionLabel.text = dayDescription
	Generate_Path()
	Place_Towers()
	emit_signal("LoadEnemies", path)

func Add_Blood(value:int):
	blood += value
	Update_Blood_Label()

func Wave_Over():
	canEdit = true
	visible = true
	waveStartButton.disabled = false
	Break_Towers()

#Sets towers to their broken state
func Break_Towers():
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			#Check if cell has index for broken state
			var brokenAtlasCoords:Vector2i = Get_Cell_Data(cell, dataBreakAtlasCoords)
			if !brokenAtlasCoords == Vector2i.ZERO: #MAGIC NUMBER - just because zero is default doesn't make this ok!!
				set_cell(main_layer, cell, main_source, brokenAtlasCoords)
