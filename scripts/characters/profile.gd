extends Resource
@export var title: String
@export var description: String
@export var sheet: Texture2D
# Eight-frame idle, walk and sprint cycles (rows), when drawn.
@export var move: Texture2D
# Wingbeat and hover speed relative to a footstep cycle.
@export var beat := 1.0
@export var liquid := false
@export var illustrated := false
@export var walk := 96.0
@export var sprint := 170.0
@export var radius := 10.0
@export var pivot := Vector2(0,-24)
@export var kit: Resource
@export var pitch := 1.0
@export var rows := 3
@export var rig := false
# Four action rows (dodge, attack, ability, hurt) for guests on the five-view sheets.
@export var act: Texture2D
