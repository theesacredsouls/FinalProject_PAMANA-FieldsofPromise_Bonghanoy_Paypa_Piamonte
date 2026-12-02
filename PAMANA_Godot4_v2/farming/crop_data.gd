extends Resource
class_name CropData
## PAMANA Map 01A: Story Mode Crop Catalog (GDD v2.0)

@export var crop_id: String = "pechay"
@export var display_name: String = "Pechay"
@export var local_name: String = "Pechay"
@export var seed_price: int = 10
@export var sell_price: int = 25
@export var watered_nights_to_mature: int = 2
@export var regrows: bool = false
@export var regrow_nights: int = 2
@export var xp_on_plant: int = 2
@export var xp_on_harvest: int = 8


static func create_story_catalog() -> Dictionary:
	var catalog: Dictionary = {}

	var pechay := CropData.new()
	pechay.crop_id = "pechay"; pechay.display_name = "Pechay"; pechay.local_name = "Pechay"
	pechay.seed_price = 10; pechay.sell_price = 25; pechay.watered_nights_to_mature = 2; pechay.xp_on_harvest = 8
	catalog["pechay"] = pechay

	var tomato := CropData.new()
	tomato.crop_id = "tomato"; tomato.display_name = "Tomato"; tomato.local_name = "Kamatis"
	tomato.seed_price = 20; tomato.sell_price = 45; tomato.watered_nights_to_mature = 3; tomato.regrows = true; tomato.xp_on_harvest = 11
	catalog["tomato"] = tomato

	var eggplant := CropData.new()
	eggplant.crop_id = "eggplant"; eggplant.display_name = "Eggplant"; eggplant.local_name = "Talong"
	eggplant.seed_price = 25; eggplant.sell_price = 55; eggplant.watered_nights_to_mature = 3; eggplant.regrows = true; eggplant.xp_on_harvest = 12
	catalog["eggplant"] = eggplant

	var corn := CropData.new()
	corn.crop_id = "corn"; corn.display_name = "Corn"; corn.local_name = "Mais"
	corn.seed_price = 35; corn.sell_price = 85; corn.watered_nights_to_mature = 4; corn.xp_on_harvest = 14
	catalog["corn"] = corn

	var rice := CropData.new()
	rice.crop_id = "rice"; rice.display_name = "Rice"; rice.local_name = "Palay"
	rice.seed_price = 40; rice.sell_price = 100; rice.watered_nights_to_mature = 5; rice.xp_on_harvest = 16
	catalog["rice"] = rice

	return catalog


const POSTGAME_SELL_PRICES := {
	"produce_banana": 160,
	"produce_papaya": 175,
	"produce_mango": 220,
	"produce_egg": 40,
	"produce_duck_egg": 60,
	"produce_goat_milk": 95,
}


static func create_full_catalog() -> Dictionary:
	var catalog := create_story_catalog()

	var sitaw := CropData.new()
	sitaw.crop_id = "sitaw"; sitaw.display_name = "Sitaw"; sitaw.local_name = "Sitaw"
	sitaw.seed_price = 45; sitaw.sell_price = 115; sitaw.watered_nights_to_mature = 3
	sitaw.regrows = true; sitaw.regrow_nights = 2; sitaw.xp_on_plant = 4; sitaw.xp_on_harvest = 18
	catalog["sitaw"] = sitaw

	var kalabasa := CropData.new()
	kalabasa.crop_id = "kalabasa"; kalabasa.display_name = "Kalabasa"; kalabasa.local_name = "Kalabasa"
	kalabasa.seed_price = 55; kalabasa.sell_price = 140; kalabasa.watered_nights_to_mature = 4
	kalabasa.regrows = false; kalabasa.xp_on_plant = 5; kalabasa.xp_on_harvest = 22
	catalog["kalabasa"] = kalabasa

	return catalog
