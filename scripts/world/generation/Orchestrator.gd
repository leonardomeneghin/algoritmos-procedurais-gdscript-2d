extends Node2D


const WIDTH := 160#columns in map
const HEIGHT := 90 #lines in map
const TILE_SIZE := 6 # how huge a tile in screen is (in pixels)

@export var global_seed : int = 1337
@export var show_numbers_debug : bool = false
@export var use_cellular_automate : bool = true
@export var use_noise_gen : bool = true
@export var generate_surface : bool = true
@export var generate_caves : bool = true
@export var noise_scale : float = 0.3
@export var cave_level : float = 0.5


var grid: TileGrid #grid[x][y] it hold the value in tile
var utils : WorldGenUtils = WorldGenUtils.new()
var _cellular_automate : CellularAutomation
var _noise_gen : NoiseGen
var _surface_gen : SurfaceGenerator
var _cave_generator : CaveGenerator
var _tunnel_generator : TunnelGenerator

func _ready() -> void:
	_noise_gen = NoiseGen.new(noise_scale, cave_level, global_seed)
	_surface_gen = SurfaceGenerator.new(_noise_gen)
	grid = TileGrid.new(WIDTH, HEIGHT, global_seed)
	grid.generate_grid(TileGrid.Tile.STONE)
	
	if use_cellular_automate:
		_cellular_automate = CellularAutomation.new()
	if generate_caves:
		_cave_generator = CaveGenerator.new(_noise_gen)
	run()

func consider_surface_line_on_draw(x:int, y:int) -> bool:
	return (not generate_surface or y < grid.surface_line[x])

# draw function, just read and paint squares
func _draw() -> void:
	var rect : Rect2
	var color : Color
	for x in WIDTH:
		for y in HEIGHT:
			rect = Rect2(x * TILE_SIZE, y * TILE_SIZE, TILE_SIZE, TILE_SIZE)
			var tile = grid.grid[x][y]
			color =  TileGrid.TILE_COLORS[tile]
			var obj = grid.get_tile(x, y)
			if  obj == grid.Tile.AIR and (consider_surface_line_on_draw(x, y) ):
				color = TileGrid.Tile.AIR
			draw_rect(rect, color) # Desenha a parte do ar
	# TODO: no futuro, tentar isolar esses dois IFs num componente de debug proprio
	if show_numbers_debug:
		for x in WIDTH:
			for y in HEIGHT:
				var txt := str(_cellular_automate.count_solid_neighbors(x, y, grid))
				var pos := Vector2(x * TILE_SIZE + 8, y * TILE_SIZE + 16)
				draw_string(ThemeDB.fallback_font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.YELLOW)
				var v_y_0 = Vector2(0, WIDTH) * TILE_SIZE
				var v_y = Vector2(y, WIDTH) * TILE_SIZE
				draw_line(v_y_0, v_y, Color.YELLOW)
	if show_numbers_debug:
		for x in WIDTH +1:
			var v_x_0 = Vector2(x, 0) * TILE_SIZE
			var v_x = Vector2(x, HEIGHT) * TILE_SIZE
			draw_line(v_x_0, v_x, Color.YELLOW)
		for y in HEIGHT +1:
			var v_y_0 = Vector2(0, y) * TILE_SIZE
			var v_y = Vector2(WIDTH, y) * TILE_SIZE
			draw_line(v_y_0, v_y, Color.YELLOW)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		generate_random_world()
		run()
	elif event.is_action_pressed("ui_right") :
		run()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_N:
		show_numbers_debug = not show_numbers_debug
		queue_redraw() # tells godot to call _draw()
		

func generate_random_world() -> void:
	global_seed = randi() #Gera nova seed
	_noise_gen = NoiseGen.new(noise_scale, cave_level, global_seed)
	grid = TileGrid.new(WIDTH, HEIGHT, global_seed) #Alimenta o grid
	grid.generate_grid(TileGrid.Tile.AIR) # gera novo grid
	if generate_surface && _surface_gen:
		_surface_gen = SurfaceGenerator.new(_noise_gen) #configura o objeto noise com a seed

func run() -> void:
	if use_cellular_automate && _cellular_automate:
		_cellular_automate.run(grid)
	if use_noise_gen && _noise_gen: 
		_noise_gen.noise_fill(grid, global_seed)
	if generate_surface && _surface_gen:
		_surface_gen.generate_surface(grid)
		#decide de fato o tile
		for x in range(grid.width):
			for y in range(grid.height):
				grid.grid[x][y] = tile_for(x, y, grid.surface_line[x])
	queue_redraw()

#decide o que tem na coordenada x,y sabendo onde esta a superficie naquela coluna
func tile_for(x:int, y:int, surface_y: int) -> int:
	var depth:= y - surface_y
	if depth < 0: #acima do chao
		return TileGrid.Tile.AIR
	if _cave_generator && _cave_generator.is_cave(x, y, depth): #caverna
		return TileGrid.Tile.AIR
	#O GDScript usa avaliação de curto-circuito: no && (ou and), assim que um operando é falso, os seguintes nem são avaliados
	if generate_caves && _cave_generator && depth < _cave_generator.DIRT_DEPTH: #terra ja que ainda nao eh caverna nem superficie
		return TileGrid.Tile.DIRT
	return TileGrid.Tile.STONE # O restante eh pedra
