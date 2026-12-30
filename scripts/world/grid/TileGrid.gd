class_name TileGrid extends RefCounted
enum Tile{AIR, STONE, DIRT, SAND} # holds the type, 0 for air, 1 for STONE
const TILE_COLORS = {
	Tile.AIR : Color(0.08, 0.08, 1),
	Tile.STONE: Color(0.5, 0.5, 0.55),
	Tile.DIRT: Color(0.45, 0.3, 0.18),
	Tile.SAND: Color(0.894, 0.678, 0.057, 1.0)
}
const SKY_COLOR := Color(0.45, 0.7, 0.95)

var width : int #columns in map
var height : int #lines in map
var global_seed : int
var _grid : Array[Array]
var grid : Array[Array] :
	get:
		return _grid
	set(value):
		if not value: #TODO testar se isso funciona inruntime
			push_error("grid is null inside TileGrid:", get_class() )
		_grid = value

func _init(w : int, h:int, gs : int) -> void:
	width = w
	height = h
	global_seed = gs
	
	 #Largura do mundo

var _surface_line : PackedInt32Array # Aqui eh a linha onde o chao inicia, na coluna x
var surface_line : PackedInt32Array :
	get:
		return _surface_line
	set(value):
		_surface_line = value

func generate_grid(fill_with : int ) -> void:
	grid.clear()
	for x in width:
		var column : Array = []
		for y in height:
			column.append(fill_with) # each column created will be filled 
		grid.append(column) # then we append our column to the grid
	random_fill(0.45) # usa um valor numerico para decidir o % de chance de sair pedra
# Is the cell INSIDE our map?
# returns true or false
func _in_bounds(x: int, y:int) -> bool:
	return x >= 0 and x < width and y >= 0 and y < height

func is_border(x:int , y:int)-> bool:
	return x == 0 or x == width -1 or y == 0 or y == height -1

func random_fill(stone_chance: float) -> void:
	for x in width:
		for y in height:
			if is_border(x, y) or WorldGenUtils.hash01(x, y, global_seed) < stone_chance:
				grid[x][y] = Tile.STONE
			else:
				grid[x][y] = Tile.AIR

# Read a cell and returns it type. A stone counts like outside map.
func get_tile(x : int, y : int) -> int:
	if not _in_bounds(x, y):
		return Tile.STONE #if not in your MAP, just return STONE for this
	return grid[x][y]

# Shortcut: there is something solid here?
func is_solid(x: int, y: int) -> bool:
	return get_tile(x, y) != Tile.AIR

func resize_surface_width() -> void:
	surface_line.resize(width)
