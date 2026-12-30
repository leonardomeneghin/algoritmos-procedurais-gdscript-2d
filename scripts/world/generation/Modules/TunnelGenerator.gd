# Aqui exploraremos os tuneis de ruidos
class_name TunnelGenerator extends RefCounted

const TUNNEL_MIN_DEPTH := 10
const TUNNEL_SCALE_X := 0.025      # zoom menor em x: túneis esticados na horizontal
const TUNNEL_SCALE_Y := 0.06
const TUNNEL_WIDTH := 0.02         # espessura do túnel (em unidades de ruído)

#tunel eh onde o ruido cruza 0.5, ou seja, linha entre alto e o baixo
var _noise : NoiseGen
func _init(noise : NoiseGen) -> void:
	if not noise:
		push_error("noise generator inside surface generator is null")
	_noise = noise

func is_tunnel(x: int, y:int, depth: int) -> bool:
	if depth < TUNNEL_MIN_DEPTH:
		return false
	var n := _noise.fbm(x * TUNNEL_SCALE_X + 1000, y * TUNNEL_SCALE_Y+ 1000, 2)
	return absf(n - 0.5) < TUNNEL_WIDTH
