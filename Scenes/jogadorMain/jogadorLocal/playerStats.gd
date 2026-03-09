extends Node
class_name PlayerStats

# ===================== ESTRUTURA DE UM STAT =====================
class Stat:
	var nome: String
	var valor: float
	var base: float

	# Construtor do stat
	func _init(n: String, v: float):
		nome = n
		valor = v
		base = v

	# Reseta o valor ao base
	func reset():
		valor = base

# ===================== DADOS DO JOGADOR =====================
var stats: Dictionary = {}  # id → Stat

# ===================== INICIALIZAÇÃO =====================
func _ready():
	inicializar_stats()

# Inicializa os stats padrão do jogador
func inicializar_stats():
	stats[1] = Stat.new("HP Máximo", 100)
	stats[2] = Stat.new("HP Atual", 100)
	stats[20] = Stat.new("Ataque", 10)
	stats[30] = Stat.new("Velocidade", 120)
	stats[31] = Stat.new("Velocidade de Ataque", 1.0)

# ===================== FUNÇÕES DE MANIPULAÇÃO =====================

# Reseta HP atual para o valor máximo
func resetar_vitais():
	if stats.has(1) and stats.has(2):
		stats[2].valor = stats[1].valor

# Modifica um stat diretamente (efeito imediato)
func modificar_stat(nome_stat: String, valor: float):
	for stat in stats.values():
		if stat.nome == nome_stat:
			stat.valor += valor
			return

# Modifica um stat temporariamente por uma duração
func modificar_stat_temporario(nome_stat: String, valor: float, duracao: float):
	for stat in stats.values():
		if stat.nome == nome_stat:
			stat.valor += valor
			await get_tree().create_timer(duracao).timeout
			stat.valor -= valor
			return

# Adiciona bônus permanente ao stat (modifica base e valor)
func adicionar_bonus_permanente(nome_stat: String, valor: float):
	for stat in stats.values():
		if stat.nome == nome_stat:
			stat.valor += valor
			stat.base += valor
			return

# ===================== FUNÇÕES DE SALVAMENTO =====================

# Retorna os stats em formato de dicionário para salvar
func exportar_stats() -> Dictionary:
	var exportados: Dictionary = {}
	for stat in stats.values():
		exportados[stat.nome] = stat.valor
	return exportados

# Restaura os stats a partir de um dicionário salvo
func importar_stats(dados: Dictionary):
	for nome in dados.keys():
		for stat in stats.values():
			if stat.nome == nome:
				stat.valor = dados[nome]
				break

# ===================== UTILITÁRIO =====================

# Retorna o valor atual de um stat pelo nome
func get_stat(nome_stat: String) -> float:
	for stat in stats.values():
		if stat.nome == nome_stat:
			return stat.valor
	return 0.0

func aplicar_stats_item(item: ItemBase):
	for nome in item.stats.keys():
		modificar_stat(nome, item.stats[nome])
		
func remover_stats_item(item: ItemBase):
	for nome in item.stats.keys():
		modificar_stat(nome, -item.stats[nome])
		modificar_stat(nome, item.stats[nome])
