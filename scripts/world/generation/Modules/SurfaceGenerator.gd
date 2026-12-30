class_name SurfaceGenerator extends RefCounted
# Classe responsavel por controlar a geracao da superficie no mundo

# SURFACE
const SURFACE_BASE:= 0.3 # a superficie fica a 30% da altura
const SURFACE_AMPLITUDE := 12 # o quanto a superficie pode subir ou descer, em celulas
const SURFACE_SCALE := 0.02 # zoom baixo = montanhas mais largas\



var _noise : NoiseGen
func _init(noise : NoiseGen) -> void:
	if not noise:
		push_error("noise generator inside surface generator is null")
	_noise = noise

func generate_surface(grid: TileGrid) -> void:
	grid.resize_surface_width()
	for x in range(grid.width):
		grid.surface_line[x] = surface_height(x, grid)
		#for y in range(grid.height):
			#grid.grid[x][y] = tile_for(x, y, grid.surface_line[x])
# Altura da superficie na coluna X, versao ruido
func surface_height(x : int, grid: TileGrid) -> int:
	var n:= _noise.fbm(x * SURFACE_SCALE, 500.0, 3) #y eh fixo em 500, pois queremos ruido 1D numa curva
	return int(grid.height * SURFACE_BASE + (n - 0.5) * 2.0 * SURFACE_AMPLITUDE)
