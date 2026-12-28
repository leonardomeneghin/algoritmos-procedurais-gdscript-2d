class_name CellularAutomation extends RefCounted
const SMOOTH_PASSES :=4 # Quantidade de rodadas do automato celular.

#var grid : TileGrid
#func _init(g: TileGrid) -> void:
	#grid = g
# contar quanto dos 8 vizinhos de (x,y) sao solidos
func count_solid_neighbors(x:int, y:int, grid : TileGrid) -> int:
	var count:=0
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			if dx == 0 and dy == 0: # a propria celula nao eh vizinha dela
				continue
			if grid.is_solid(x + dx, y + dy):
				count+=1
	return count

func run(grid : TileGrid) -> void:
	var new_grid :Array[Array]= []
	var HEIGHT = grid.grid[0].size() # Quantas colunas
	var WIDTH = grid.grid.size() # Quantas linhas
	for x in WIDTH:
		var column : Array = []
		for y in HEIGHT:
			var n := count_solid_neighbors(x, y, grid)
			if n>SMOOTH_PASSES:
				column.append(TileGrid.Tile.STONE)
			elif n<SMOOTH_PASSES :
				column.append(TileGrid.Tile.AIR)
			else:
				column.append(grid.grid[x][y])
		new_grid.append(column)
	grid.grid = new_grid
