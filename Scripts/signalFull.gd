extends Node

# ===============================
# INVENTORY
# ===============================

signal show_item_info(item_data)
signal request_use_item(item_data)
signal request_sell_item(item_data)
signal request_upgrade_item(item_data)
signal request_swap_item(slot_from, slot_to)
signal request_remove_item(item)

# ===============================
# BUILD
# ===============================

signal equip_item(item_data)
signal unequip_item(item_data)

# ===============================
# SCORE / UI
# ===============================

signal gold_updated(new_value)
signal stats_updated()
