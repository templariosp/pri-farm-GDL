class_name BuySeedButton
extends BaseButton

@export var crop_data : CropData

@onready var price_text : Label = $PriceText
@onready var icon : TextureRect = $Icon

# Configure the button display and wire up the pressed signal
func _ready():
	pressed.connect(_on_pressed)
	
	# Guard: skip setup if no crop data is assigned in the Inspector
	if not crop_data:
		return
	
	price_text.text = "Pc$" + str(crop_data.seed_price)
	
# Forward the purchase request to the GameManager singleton
func _on_pressed():
	GameManager.try_buy_seed(crop_data)
