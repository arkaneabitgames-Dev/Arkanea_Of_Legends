extends Resource
class_name ScorePoint

# ==========================================================
# ENUM DOS TIPOS DE MOEDA
# ==========================================================

enum ScoreType {
	GOLD,
	DIAMOND,
	GAME_COIN,
	EVENT_COIN,
	CLAN_TROPHY,
	KILLER_COUNT
}

# ==========================================================
# DADOS
# ==========================================================

@export var score_type : ScoreType
@export var icon : Texture2D
@export var amount : int = 0

# ==========================================================
# APLICAR DIRETAMENTE NO GAMESTATE
# ==========================================================

func apply():
	gameState.add_currency(score_type, amount)
