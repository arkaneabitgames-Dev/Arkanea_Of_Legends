extends TextureButton

func _ready():
	pressed.connect(_on_pressed)

func _on_pressed():

	var reward_system = RewardSystem.new()

	reward_system.give_random(
		RewardSystem.RewardCategory.EQUIPMENT,
		1,
		ItemEquipment.TierType.I
	)
