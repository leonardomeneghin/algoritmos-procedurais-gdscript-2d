## Essa classe faz exatamente a mesma coisa que FastNoiseLite da Godot
class_name NoiseGen extends RefCounted
#TODO: pode-se melhorar a forma como a variavel p_seed esta sendo utilizada.
var _noise_scale : float = 0.15
var noise_scale: # Get and Set in godot
	get:
		return _noise_scale
	set(value):
		_noise_scale = value

var _cave_level : float = 0.5
var cave_level : float :
	get: 
		return _cave_level
	set(value):
		_cave_level = value

var _seed : int
var global_seed : int :
	get: return _seed
	set(value):
		_seed = value

var _fast_noise : FastNoiseLite

func _init(p_noise_scale : float, p_cave_level, p_seed : int) -> void:
	global_seed = p_seed
	noise_scale = p_noise_scale
	cave_level = p_cave_level
	setup_fast_noise_lite(p_seed)

func setup_fast_noise_lite(seed: int) -> bool:
	var fn = FastNoiseLite.new()
	fn.seed = seed
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = noise_scale
	fn.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn.fractal_octaves = 4
	_fast_noise = fn
	return true
# Soma varias camadas de ruido. Cada uma com o dobro de detalhe e metade da forca.
# Usamos assim para normalizar, pois get_noise_2d retorna valores entre -1 e 1
# normalizamos somando 1 e dividimos pela metade, pois metade de 2 vale 1.
func fast_fbm(x:float, y:float) -> float:
	return (_fast_noise.get_noise_2d(x, y) + 1.0) * 0.5

# Ruido de valor: sorteia valores em cantos de uma malha e faz mistura suave entre eles
func value_noise(x:float, y:float, p_seed : int = global_seed) -> float:
	var x0 := floori(x) #canto da malha a esquerda
	var y0 := floori(y) #canto da malha a direita
	var tx := WorldGenUtils.smooth_fade(x - x0) # o quao perto do canto seguinte em x
	var ty := WorldGenUtils.smooth_fade(y - y0)
	var v00 := WorldGenUtils.hash01(x0, y0, p_seed)
	var v01 := WorldGenUtils.hash01(x0, y0 + 1, p_seed)
	var v10 := WorldGenUtils.hash01(x0 + 1, y0, p_seed)
	var v11 := WorldGenUtils.hash01(x0 + 1, y0 + 1, p_seed)
	var top := lerpf(v00, v10, tx) #mistura os tres cantos de cima
	var bottom := lerpf(v01, v11, tx) #Mistura ois tres cantos de baixo
	var all_mixed := lerpf(top, bottom, ty) #mistura cima com baixo
	return all_mixed

# fBm: soma varias camadas de ruido, cada uma o dobro de detalhe e metade da forca.
func fbm(x: float, y:float, octaves:int, p_seed : int = global_seed) -> float:
	var total:= 0.0
	var amplitude:= 1.0
	var frequency:= 1.0
	var max_total:= 0.0
	for i in octaves:
		total+= value_noise(x*frequency, y*frequency, p_seed) * amplitude
		max_total += amplitude
		amplitude *= 0.5
		frequency *= 2.0
	return total / max_total

func noise_fill(grid : TileGrid, p_seed : int = global_seed) -> TileGrid:
	var width : int = grid.grid.size()
	var height : int = grid.grid[0].size()
	var noised_grid := grid.grid
	for x in width:
		for y in height:
			var n:=fast_fbm( x * noise_scale, y * noise_scale) #fast_fbm nao usa a seednem cave_Level no parametro da funcao, mas na inicializacao
			if n <= cave_level:
				noised_grid[x][y] = TileGrid.Tile.AIR
			if grid.is_border(x, y): # Quanto maior o numero cave_level, menos ar existe no mapa
				noised_grid[x][y] = TileGrid.Tile.STONE
	grid.grid = noised_grid
	return grid
