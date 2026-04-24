class_name FarmManager
extends  Node

enum TileType
{
	GRASS,
	TILLED,
	TILLED_WATERED
}

class TileInfo:
	var tilled : bool
	var watered : bool
	var crop : Crop

@onready var tile_map : TileMapLayer = $FarmTileMap
var tile_info : Dictionary[Vector2i, TileInfo]
var crop_scene : PackedScene = preload("res://Scenes/crop.tscn")

# Maps each logical tile type to its atlas position in the TileSet
var tile_atlas_coords : Dictionary[TileType, Vector2i] = {
	TileType.GRASS: Vector2i(0, 0),
	TileType.TILLED: Vector2i(1, 0),
	TileType.TILLED_WATERED: Vector2i(0, 1)
}

func _ready ():
	GameManager.NewDay.connect(_on_new_day)
	GameManager.HarvestCrop.connect(_on_harvest_crop)
	
	# create a new TileInfo for each tile on our map
	for cell in tile_map.get_used_cells():
		tile_info[cell] = TileInfo.new()
	
# Reset watered tiles and revert empty tilled tiles to grass
func _on_new_day (_day : int):
	for tile_pos in tile_map.get_used_cells():
		if tile_info[tile_pos].watered:
			_set_tile_state(tile_pos, TileType.TILLED)
		elif tile_info[tile_pos].tilled:
			if tile_info[tile_pos].crop == null:
				_set_tile_state(tile_pos, TileType.GRASS)
	
# Clean up the tile after a crop is harvested and sold
func _on_harvest_crop (crop : Crop):
	tile_info[crop.tile_map_coords].crop = null
	_set_tile_state(crop.tile_map_coords, TileType.TILLED)
	
# Attempt to till the tile under the player
func try_till_tile (player_pos : Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	
	# return if there's a crop on the tile
	if tile_info[coords].crop:
		return
	
	# return if tile is already tilled
	if tile_info[coords].tilled:
		return
	
	_set_tile_state(coords, TileType.TILLED)

# Attempt to water the tile under the player	
func try_water_tile (player_pos: Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	
	# return if the tile is not tilled
	if not tile_info[coords].tilled:
		return
	
	_set_tile_state(coords, TileType.TILLED_WATERED)
	
	# if there's a crop on the tile, water it
	if tile_info[coords].crop:
		tile_info[coords].crop.watered = true
	
# Attempt to plant a seed on the tile under the player
func try_seed_tile (player_pos: Vector2, crop_data: CropData):
	var coords : Vector2i = tile_map.local_to_map(player_pos) 

	# return if the tile isn't tilled 
	if not tile_info[coords].tilled: 
		return 
		
	# return if there's already a crop 
	if tile_info[coords].crop: 
		return 
		
	# return if we have no seeds 
	if GameManager.owned_seeds[crop_data] <= 0: 
		return 
		
	var crop : Crop = crop_scene.instantiate() 
	add_child(crop) 
	crop.global_position = tile_map.map_to_local(coords) 
	crop.set_crop(crop_data, is_tile_watered(coords), coords) 
	
	tile_info[coords].crop = crop 
	
	GameManager.consume_seed(crop_data)

# Attempt to harvest a fully grown crop
func try_harvest_tile(player_pos: Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	
	# return if there's no crop
	if not tile_info[coords].crop:
		return
	
	# return if the crop's not yet harvestable
	if not tile_info[coords].crop.harvestable:
		return
	
	GameManager.harvest_crop(tile_info[coords].crop)
	tile_info[coords].crop = null
	
func is_tile_watered(pos: Vector2) -> bool:
	var coords := tile_map.local_to_map(pos)
	return tile_info[coords].watered

# Update both the visual tile and its logical state in one place
func _set_tile_state (coords: Vector2i, tile_type: TileType):
	tile_map.set_cell(coords, 0, tile_atlas_coords[tile_type])
	
	match tile_type:
		TileType.GRASS:
			tile_info[coords].tilled = false
			tile_info[coords].watered = false
		TileType.TILLED:
			tile_info[coords].tilled = true
			tile_info[coords].watered = false
		TileType.TILLED_WATERED:
			tile_info[coords].tilled = true
			tile_info[coords].watered = true
