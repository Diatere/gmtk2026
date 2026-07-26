extends Button

@export var LabelText:String
@onready var label = $Text

# Called when the node enters the scene tree for the first time.
func _ready():
	label.text = LabelText
