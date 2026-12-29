class_name SurfaceGenerator extends RefCounted
# Classe responsavel por controlar a geracao da superficie no mundo

# SURFACE
const SURFACE_BASE:= 0.3 # a superficie fica a 30% da altura
const SURFACE_AMPLITUDE := 12 # o quanto a superficie pode subir ou descer, em celulas
const SURFACE_SCALE := 0.02 # zoom baixo = montanhas mais largas
const DIRT_DEPTH := 6 # ate qual profundidade existe terra

const CAVE_SCALE := 0.07 # zoom dos ruidos da caverna
const CAVE_MIN_DEPTH := 8 # a partir de qual profundidade tem-se cavernas, evita colar caverna na superficie
const CAVE_LEVEL_SHALLOW := 0.7 # perto da superficie: dificil abrir caverna
const CAVE_LEVEL_DEEP := 0.58 # mais facil abrir caverna ao fundo
const DEEP_AT := 50 # quando eh considerado o "fundo"

var _noise : NoiseGen
func _init(noise : NoiseGen) -> void:
	if not noise:
		push_error("noise generator inside surface generator is null")
	_noise = noise
func generate_surface(grid: TileGrid) -> void:
	grid.resize_surface_width()
	for x in range(grid.width):
		grid.surface_line[x] = surface_height(x, grid)
		for y in range(grid.height):
			grid.grid[x][y] = tile_for(x, y, grid.surface_line[x])
# Altura da superficie na coluna X, versao ruido
func surface_height(x : int, grid: TileGrid) -> int:
	var n:= _noise.fbm(x * SURFACE_SCALE, 500.0, 3) #y eh fixo em 500, pois queremos ruido 1D numa curva
	return int(grid.height * SURFACE_BASE + (n - 0.5) * 2.0 * SURFACE_AMPLITUDE)

func is_cave(x : int, y: int, depth : int) -> bool:
	if depth < CAVE_MIN_DEPTH:
		return false
	var t:= clampf(float(depth) / DEEP_AT, 0.0, 1.0) # Quando mais proximo de 0.0, raso, mais proximo de 1.0 fundo
	var level := lerpf(CAVE_LEVEL_SHALLOW, CAVE_LEVEL_DEEP, t) # Interpola entre onde eh considerado raso e fundo ao passo de t
	return _noise.fbm(x * CAVE_SCALE, y * CAVE_SCALE, 4) > level

#decide o que tem na coordenada x,y sabendo onde esta a superficie naquela coluna
func tile_for(x:int, y:int, surface_y: int) -> int:
	var depth:= y - surface_y
	if depth < 0: #acima do chao
		return TileGrid.Tile.AIR
	if is_cave(x, y, depth): #caverna
		return TileGrid.Tile.AIR
	if depth < DIRT_DEPTH: #terra ja que ainda nao eh caverna nem superficie
		return TileGrid.Tile.DIRT
	return TileGrid.Tile.STONE # O restante eh pedra
