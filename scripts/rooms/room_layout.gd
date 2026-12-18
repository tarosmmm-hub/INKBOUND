## Medidas de una sala del Reino Plegado: 13 × 7 baldosas y 4 puertas (documento:
## "La sala · 13 × 7 baldosas, 4 puertas"). Vista 3/4 cenital: la pared de arriba muestra
## su cara (estanterías) y por eso es más alta que la de abajo.
class_name RoomLayout
extends RefCounted

const TILE: float = 120.0
const COLS: int = 13
const ROWS: int = 7
const SCREEN: Vector2 = Vector2(1920, 1080)
const WALL_TOP: float = 150.0
const WALL_SIDE: float = 180.0
const WALL_BOTTOM: float = 90.0
const DOOR_WIDTH: float = 120.0

enum Side { TOP, BOTTOM, LEFT, RIGHT }


static func play_rect() -> Rect2:
	return Rect2(WALL_SIDE, WALL_TOP, COLS * TILE, ROWS * TILE)


static func tile_center(col: int, row: int) -> Vector2:
	var r := play_rect()
	return r.position + Vector2((col + 0.5) * TILE, (row + 0.5) * TILE)


static func door_center(side: int) -> Vector2:
	var r := play_rect()
	match side:
		Side.TOP: return Vector2(r.get_center().x, r.position.y)
		Side.BOTTOM: return Vector2(r.get_center().x, r.end.y)
		Side.LEFT: return Vector2(r.position.x, r.get_center().y)
		_: return Vector2(r.end.x, r.get_center().y)
