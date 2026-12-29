extends Node2D
@export var use_cellular_automate : bool = true

const WIDTH := 160#columns in map
const HEIGHT := 90 #lines in map
const TILE_SIZE := 6 # how huge a tile in screen is (in pixels)

@export var global_seed : int = 1337
@export var show_numbers_debug : bool = false

var grid: TileGrid #grid[x][y] it hold the value in tile
var utils : WorldGenUtils = WorldGenUtils.new()
var _cellular_automate : CellularAutomation
var _noise_gen : NoiseGen
var _surface_gen : SurfaceGenerator

@export var use_noise_gen : bool = true
@export var generate_surface : bool = true
@export var noise_scale : float = 0.3
@export var cave_level : float = 0.5


func _ready() -> void:
	_noise_gen = NoiseGen.new(noise_scale, cave_level, global_seed)
	_surface_gen = SurfaceGenerator.new(_noise_gen)
	grid = TileGrid.new(WIDTH, HEIGHT, global_seed)
	grid.generate_grid(TileGrid.Tile.STONE)
	if use_cellular_automate:
		_cellular_automate = CellularAutomation.new()
	if use_noise_gen:
		_noise_gen.noise_fill(grid, global_seed)
	# o if abaixo existe para nao fazer round-trip ao gerar o grid com ou sem surface.
	# mas talvez seja melhor gerar o grid com uma surface plana ao inves de nao gerar ou gerar apenas fundo
	# deixo isso em aberto para quando for usar num jogo.
	if generate_surface:
		_surface_gen.generate_surface(grid)
	queue_redraw() # tells godot to call _draw()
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
			if  obj == grid.Tile.AIR and y < grid.surface_line[x]:
				color = TileGrid.SKY_COLOR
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
		generate_random_global_seed()
		grid = TileGrid.new(WIDTH, HEIGHT, global_seed)
		grid.generate_grid(TileGrid.Tile.AIR)
		_surface_gen = SurfaceGenerator.new(NoiseGen.new(noise_scale, cave_level, global_seed))
		_surface_gen.generate_surface(grid)
		queue_redraw()
	elif event.is_action_pressed("ui_right") && _cellular_automate:
		_cellular_automate.run(grid)
		if use_noise_gen: _noise_gen.noise_fill(grid, global_seed)
		queue_redraw()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_N:
		show_numbers_debug = not show_numbers_debug
		queue_redraw()
		

func generate_random_global_seed() -> void:
	global_seed = randi()
	
