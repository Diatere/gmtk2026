extends TileMap

#I don't know why I put the main logic is in the tilemap and not the main node   : |

#Code based on: https://github.com/Goldenlion5648/GodotAStarGridDemo/tree/master
@onready var castleScene = preload("res://Scenes/Towers/castle.tscn")
@onready var towerDisplayScene = preload("res://Scenes/tower_selection_display.tscn")
@onready var bloodLabel = $Blood
@onready var descriptionLabel = $Description
@onready var waveStartButton = $"../StartWaveButton"
@onready var undoButton = $"../UndoButton"
@onready var selectionBox = $SelectionBox
@onready var timer = $Timer
@onready var area2D = $Area2D
@onready var menuButtons = $"../MenuButtons"

@export var debug:bool

var blood = 100
var storeBlood = blood
var displayedBlood = blood
var astargrid = AStarGrid2D.new()
var path:Array[Vector2]
var canEdit:bool = true
var selectedAtlasCoords:Vector2i = emptyAtlasCoords
var spawnTileCoords:Vector2i
var castleTileCoords:Vector2i
var main_layer:int = 0

const shopLayer = 0
const main_source = 2
const emptyAtlasCoords = Vector2i(1,1)
const tempTileCoords = Vector2i(999, 999)
const spawnTileAtlasCoords = Vector2i(3,7)
const castleTileAtlasCoords = Vector2i(6, 0)
const gridRect = Rect2i(1, 1, 21, 19)
const selectRect = Rect2i(30,9,3,3)
const baseDescription = "\nSelect a tower in the menu on the right, then click/drag on the board to place it.\n\nYou can also right click placed towers to sell them."
const dayDescription = "Survive until night!"
const towerOffset:Vector2 = Vector2(2, 0) #Offset applied to all towers to better align them with tilemap
const breakOffset:Vector2i = Vector2i(2, 0) #Position of broken towers on atlas grid
const invalidBreak:Vector2i = Vector2i(-1, -1)

const dataWeight = "weight"
const dataReplaceable = "replaceable"
const dataCost = "cost"
const dataTowerPath = "towerPath"
const dataDescription = "description"
const dataBreakable = "canBreak"
const dataName = "name"

signal LoadEnemies(path:Array[Vector2])
signal EnemyPositions(positions:Array[Vector2])

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.AddBlood.connect(Add_Blood)
	SignalBus.WaveOver.connect(Wave_Over)
	descriptionLabel.text = baseDescription
	#Setup stuff
	Set_Level()
	Store_Grid()
	Setup_Grid()
	Generate_Path() #Called to get positions of castle+spawn
	Place_Persistent_Towers()
	Update_Blood_Label()
	Update_Undo_Button()

func Set_Level():
	#Set chosen level as main layer
	main_layer = Global.Level
	#Disable all other level layers
	var toKeep = [main_layer, shopLayer]
	for layer in get_layers_count():
		if !toKeep.has(layer):
			set_layer_enabled(layer, false)

func _process(_delta):
	#NOTE - bad implementation, should look for any mouse event then do thing according to button pressed
	#Check for mouse input
	if canEdit:
		var mousePos:Vector2 = local_to_map(get_global_mouse_position())
		if selectRect.has_point(mousePos):
			Set_Description(get_cell_atlas_coords(shopLayer, mousePos))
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
	#DEBUG
	if debug:
		if Input.is_action_pressed("ui_accept"):
			blood += 1000

func Set_Description(atlasIdx:Vector2i):
	descriptionLabel.text = str(Get_Atlas_Data(atlasIdx, dataName)) +"\nCost: " + str(Get_Atlas_Data(atlasIdx, dataCost)) + "\n\n" + str(Get_Atlas_Data(atlasIdx, dataDescription))

#Sets the cell at the given coordinates, if that cell is allowed to be overwritten
#Also changes the seletected cell if that rect is clicked
func Handle_Cell_Click(coordinates:Vector2i, newCell:Vector2i):
	#Check if point clicked is within the grid + a different cell
	var oldCell = get_cell_atlas_coords(main_layer, coordinates)
	if gridRect.has_point(coordinates) && !Check_Cell_Match(oldCell, newCell):
		#Check if cell can be replaced + afforded
		if Get_Cell_Data(coordinates, dataReplaceable) && blood >= Get_Atlas_Data(newCell, dataCost):
			Calculate_Blood(coordinates, newCell)
			set_cell(main_layer, coordinates, main_source, newCell)
			Update_Undo_Button()
	#Check if point clicked is within the selection area
	elif selectRect.has_point(coordinates):
		#Move selection box
		selectionBox.visible = true
		selectionBox.position = M2L_Offset(coordinates)
		#Set selected tower
		selectedAtlasCoords = get_cell_atlas_coords(shopLayer, coordinates)



#Checks if all cells  the same, including broken versions of towers
func Check_Cell_Match(oldCell:Vector2i, newCell:Vector2i):
	if newCell == oldCell:
		return true
	elif Get_Broken_Tower(newCell) == oldCell:
		return true
	else:
		return false

#Returns the atlas coordinates of the broken version of tower
func Get_Broken_Tower(tower) -> Vector2i:
	#Checks if broken tower exists
	if Get_Cell_Data(tower, dataBreakable):
		return get_cell_atlas_coords(main_layer, tower) + breakOffset
	else:
		return invalidBreak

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
	astargrid.cell_size = Vector2i(32, 32) #Magic number
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astargrid.update()

#Places towers which persist between rounds, as well as Tower displays
func Place_Persistent_Towers():
	#Place castle
	var castle = castleScene.instantiate()
	castle.position = M2L_Offset(castleTileCoords)
	add_sibling.call_deferred(castle)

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
		path.append(to_global(M2L_Offset(cell)))

#Places appropriate towers on each tile
func Place_Towers():
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			#Spawn tower depending on cell type
			var towerPath:String = Get_Cell_Data(cell, dataTowerPath)
			if !towerPath.is_empty():
				var tower = load(towerPath).instantiate()
				tower.position = M2L_Offset(cell)
				add_sibling(tower)

#Gets specified custom data from cell on the grid
func Get_Cell_Data(cellIdx: Vector2i, data:String, layer:int=main_layer):
	return get_cell_tile_data(layer, cellIdx).get_custom_data(data)

#Gets specified custom data from cell on the atlas
func Get_Atlas_Data(atlasIdx: Vector2i, data:String):
	#Create a temporary tile to be read from
		#They're calling it the worst solution ever written
	set_cell(main_layer, tempTileCoords, main_source, atlasIdx)
	var cellData = Get_Cell_Data(tempTileCoords, data, main_layer)
	erase_cell(main_layer, tempTileCoords)
	return cellData

func Add_Blood(value:int):
	blood += value
	Update_Blood_Label()

func Wave_Over(_ignore):
	canEdit = true
	undoButton.visible = true
	waveStartButton.disabled = false
	waveStartButton.visible = true
	#Emit enemy positions
	Get_Enemy_Positions()
	#Break towers and store gridstate
	Break_Towers()
	Store_Grid()
	Update_Undo_Button()
	#Reset selected towers
	selectedAtlasCoords = emptyAtlasCoords
	selectionBox.visible = false
	#Tiny delay before updating stored blood to ensure enemies die first
		#NOTE - Ugly
	timer.start()
	await timer.timeout
	storeBlood = blood

#Sets towers to their broken state
func Break_Towers():
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			#Check if cell has index for broken state
			var brokenAtlasCoords:Vector2i = Get_Broken_Tower(cell)
			if !brokenAtlasCoords == invalidBreak: #MAGIC NUMBER - just because zero is default doesn't make this ok!!
				set_cell(main_layer, cell, main_source, brokenAtlasCoords)

#Copies the grid from the main layer to the storage layer
func Store_Grid():
	for cell in get_used_cells(main_layer):
		#Checks if cell is in grid
		if gridRect.has_point(cell):
			set_cell(shopLayer, cell, main_source, get_cell_atlas_coords(main_layer, cell))

#map_to_local with a slight offset applied
func M2L_Offset(cell:Vector2i) -> Vector2:
	return map_to_local(cell) + towerOffset

#Undo all actions from the current placement phase
func _on_undo_button_pressed():
	#Reset blood
	blood = storeBlood
	Update_Blood_Label()
	#Reset towers
	for cell in get_used_cells(shopLayer):
		set_cell(main_layer, cell, main_source, get_cell_atlas_coords(shopLayer, cell))

#Enables/disables undo button (see Does_Grid_Match_Storage() below)
func Update_Undo_Button():
	print("Updating")
	undoButton.disabled = Does_Grid_Match_Storage()

#Returns whether or not the grid matches the stored grid
func Does_Grid_Match_Storage() -> bool:
	#Iterate over grid
	for cell in get_used_cells(main_layer):
		#Only check cells in the grid
		if gridRect.has_point(cell):
			#Check for match
				if get_cell_atlas_coords(main_layer, cell) != get_cell_atlas_coords(shopLayer, cell):
					#Return false if any cell doesn't match
					return false
	#Return true if all cells match
	return true

func Get_Enemy_Positions():
	@warning_ignore("unassigned_variable")
	var positions:Array[Vector2]
	for body in area2D.get_overlapping_bodies():
		positions.append(body.global_position)
	emit_signal("EnemyPositions", positions)

func _on_start_wave_button_pressed():
	canEdit = false
	undoButton.visible = false
	waveStartButton.disabled = true
	waveStartButton.visible = false
	descriptionLabel.text = dayDescription
	Generate_Path()
	Place_Towers()
	emit_signal("LoadEnemies", path)
