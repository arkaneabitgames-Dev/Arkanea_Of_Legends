extends SubViewport

func _ready() -> void:
	# "world_2d" refers to this SubViewport's own 2D world.
	 # "get_tree().root" will fetch the game's main viewport.world_2d = get_tree().root.world_2d
	world_2d = get_tree().root.world_2d

@export var camera_node: Camera2D
@export var player_node: Node2D

# Velocidade de suavização (quanto maior, mais rápido a câmera alcança o jogador

func _process(_delta: float) -> void:
	# Let camera move with player
	camera_node.position = player_node.position
