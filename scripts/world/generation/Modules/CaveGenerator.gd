class_name CaveGenerator extends RefCounted

const CAVE_SCALE := 0.07 # zoom dos ruidos da caverna
const CAVE_MIN_DEPTH := 8 # a partir de qual profundidade tem-se cavernas, evita colar caverna na superficie
const CAVE_LEVEL_SHALLOW := 0.7 # perto da superficie: dificil abrir caverna
const CAVE_LEVEL_DEEP := 0.58 # mais facil abrir caverna ao fundo
const DEEP_AT := 50 # quando eh considerado o "fundo"
const DIRT_DEPTH := 6 # ate qual profundidade existe terra

var _noise : NoiseGen
func _init(noise : NoiseGen) -> void:
	if not noise:
		push_error("noise generator inside surface generator is null")
	_noise = noise
	
func is_cave(x : int, y: int, depth : int) -> bool:
	if depth < CAVE_MIN_DEPTH:
		return false
	var t:= clampf(float(depth) / DEEP_AT, 0.0, 1.0) # Quando mais proximo de 0.0, raso, mais proximo de 1.0 fundo
	var level := lerpf(CAVE_LEVEL_SHALLOW, CAVE_LEVEL_DEEP, t) # Interpola entre onde eh considerado raso e fundo ao passo de t
	return _noise.fbm(x * CAVE_SCALE, y * CAVE_SCALE, 4) > level
	
