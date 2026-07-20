class_name WorldGenerator
extends Node

const tile_set = preload("uid://700vcbl5awwx")
const coin_scene = preload("uid://bg2or7avylf1f")
const flag_scene = preload("uid://bss357waphfsd")


var noise = FastNoiseLite.new()

var WORLD_SEED : int
## Defines the number of tiles in each row of a chunk. 
const CHUNK_WIDTH = 10
## Defines the number of tiles in each column of a chunk. 
const CHUNK_HEIGHT = 20 
## From here and "below" (above) along the Y axis, solid tiles are placed. 
const FLOOR_HEIGHT = 13
## Must be even!! 
const CHUNKS = 8

func _ready() -> void:
	get_tree().paused = false 
	#print(get_tree().current_scene)
	# seed RNG 
	#seed(WORLD_SEED)
	WORLD_SEED = randi()
	# noise setup 
	noise.noise_type = FastNoiseLite.NoiseType.TYPE_SIMPLEX_SMOOTH 
	noise.seed = WORLD_SEED 
	noise.fractal_gain = 0.5
	noise.fractal_octaves = 1
	noise.frequency = 1.0 / 40.0 
	
	# Generate chunks 
	for i in range(-CHUNKS/2, CHUNKS/2):
		#print('Scheduling chunk ', i)
		call_deferred('generate_chunk', i, 0)
	
	# Generate flags 
	#print('Scheduling flags')
	call_deferred('generate_flags')
	
	#print('hello')

func generate_flags() -> void: 
	
	var free_left = get_free_coords( get_child(0), Vector2i(0, 0), Vector2i(0, CHUNK_HEIGHT) )
	var lowest_left = free_left[ free_left.size()-1 ]
	
	var flag_left = flag_scene.instantiate()
	flag_left.position = get_child(0).position + Vector2(lowest_left * tile_set.tile_size)
	
	var free_right = get_free_coords( get_child(get_child_count()-1), Vector2i(CHUNK_WIDTH-1, 0), Vector2i(CHUNK_WIDTH, CHUNK_HEIGHT)  )
	var lowest_right = free_right[ free_right.size()-1 ]
	
	var flag_right = flag_scene.instantiate()
	flag_right.position = get_child(get_child_count()-1).position + Vector2(lowest_right * tile_set.tile_size)
	
	
	add_child(flag_left)
	add_child(flag_right)
	
	pass 

func get_free_coords(layer : TileMapLayer, min : Vector2i, max : Vector2i) -> Array[Vector2i]:
	var all_cells = []
	for row in CHUNK_WIDTH: 
		for col in CHUNK_HEIGHT: 
			all_cells.append( Vector2i(row, col) )
	var used_cells = layer.get_used_cells()
	var free_cells : Array[Vector2i] = []
	for cell in all_cells:
		if not cell in used_cells and cell.x >= min.x and cell.y >= min.y and cell.x <= max.x and cell.y <= max.y:
			free_cells.append(cell)
	return free_cells

func generate_chunk(map_x : int, map_y : int) -> void:
	#print('Generating chunk (', map_x, ', ', map_y, ')')
	
	var layer := TileMapLayer.new()
	# use designated tile set 
	layer.tile_set = tile_set
	# no fuzzy 
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# enable collision 
	layer.collision_enabled = true 
	
	# move layer so different chunks don't sit on top of each other 
	layer.position = Vector2i(map_x*CHUNK_WIDTH, map_y*CHUNK_HEIGHT) * tile_set.tile_size
	
	# for each row... 
	for x in CHUNK_WIDTH: 
		# randomize terrain height 
		var height : int = roundi(noise.get_noise_1d(x)*3) + FLOOR_HEIGHT
		# fill bottom layer with dirt 
		for i in range(height, CHUNK_HEIGHT): 
			layer.set_cell( Vector2i(x,i), 0, Vector2i(1,0) ) 
		# fill topmost layer with grass 
		layer.set_cell( Vector2i(x,height), 0, Vector2i(0,0) )
		noise.seed += 1
	
	# place coin at random position 
	var free_coords = get_free_coords(layer, Vector2i(0, 9), Vector2i(CHUNK_WIDTH, CHUNK_HEIGHT-3))
	var coords = free_coords.pick_random()
	var new_coin = coin_scene.instantiate()
	layer.add_child(new_coin)
	new_coin.position = coords * tile_set.tile_size	
	
	# Add to scene 
	add_child(layer)
	
	pass 
