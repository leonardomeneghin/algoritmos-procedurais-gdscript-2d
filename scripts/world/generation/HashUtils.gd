class_name WorldGenUtils extends Node


# Hash: transforma (x, y) + semente num número "bagunçado" de 0.0 até quase 1.0.
# A mesma entrada dá SEMPRE a mesma saída.
static func hash01(x: int, y: int, p_seed : int) -> float:
	# As constantes abaixo sao numeros que foram estudados por outras pessoas.
	# Foi Yann Collet estudou essas constantes no xxHash, elas aparecem como PRIME32_5 e PRIME32_4
	# Numeros primos grandes, escolhidos para multiplicar e espalhar bits
	var h: int = (x * 374761393 + y * 668265263 + p_seed * 144665) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = h ^ (h >> 16)
	return float(h) / 4294967296.0 #divide por 2 elevado a 32 para cair entre 0 e 1
# fazer isso aqui evita bug de indice.

static func smooth_fade(t : float) -> float:
	return t*t * (3.0 - 2.0*t)
