## Fondo de la Biblioteca Inundada, siguiendo la "Captura de juego" del documento:
## estanterías infinitas en la pared de arriba, suelo de tablas índigo, paredes en sombra
## y la tinta subiendo por los bordes del suelo. Se dibuja una vez (no cada cuadro).
class_name LibraryBackdrop
extends Node2D

const BG: Color = Color("0E1019")
const WALL: Color = Color("151A29")
const WOOD: Color = Color("3A2E2A")
const WOOD_DARK: Color = Color("2A211E")
const FLOOR: Color = Color("2A2F45")
const FLOOR_LINE: Color = Color("222639")
const FLOOR_LIGHT: Color = Color("323852")
const BOOKS: Array[Color] = [
	Color("40364F"), Color("5B3A3A"), Color("3A4A5B"), Color("2F4A44"),
	Color("D9CFB6"), Color("6B5B3A"), Color("7A4A3A"),
]

@export var seed_value: int = 7


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var r := RoomLayout.play_rect()
	draw_rect(Rect2(Vector2.ZERO, RoomLayout.SCREEN), BG)
	_draw_floor(r, rng)
	_draw_top_wall(r, rng)
	_draw_side_walls(r)
	_draw_ink_seep(r)


func _draw_floor(r: Rect2, rng: RandomNumberGenerator) -> void:
	draw_rect(r, FLOOR)
	var plank_h := 40.0
	var y := r.position.y
	var row := 0
	while y < r.end.y:
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), FLOOR_LINE, 2.0)
		# Juntas escalonadas de las tablas.
		var x := r.position.x + (row % 3) * 70.0
		while x < r.end.x:
			draw_line(Vector2(x, y), Vector2(x, y + plank_h), FLOOR_LINE, 2.0)
			x += rng.randf_range(180.0, 300.0)
		# Vetas sutiles.
		if rng.randf() < 0.7:
			var vx := rng.randf_range(r.position.x, r.end.x - 120.0)
			draw_line(Vector2(vx, y + plank_h * 0.5), Vector2(vx + rng.randf_range(40, 120), y + plank_h * 0.5), FLOOR_LIGHT, 1.0)
		y += plank_h
		row += 1


func _draw_top_wall(r: Rect2, rng: RandomNumberGenerator) -> void:
	var top := Rect2(r.position.x - 30.0, 20.0, r.size.x + 60.0, r.position.y - 20.0)
	draw_rect(top, WOOD_DARK)
	var shelves := 2
	var shelf_h := (top.size.y - 16.0) / shelves
	for s in shelves:
		var base_y := top.position.y + 8.0 + (s + 1) * shelf_h
		var x := top.position.x + 10.0
		while x < top.end.x - 14.0:
			var w := rng.randf_range(10.0, 22.0)
			var h := rng.randf_range(shelf_h * 0.55, shelf_h * 0.86)
			var c: Color = BOOKS[rng.randi() % BOOKS.size()]
			c = c.darkened(0.18)
			draw_rect(Rect2(x, base_y - h, w - 2.0, h), c)
			if rng.randf() < 0.45:
				draw_line(Vector2(x + 2.0, base_y - h * 0.7), Vector2(x + w - 4.0, base_y - h * 0.7), c.lightened(0.25), 1.5)
			x += w
			if rng.randf() < 0.06:
				x += rng.randf_range(10.0, 30.0)
		draw_rect(Rect2(top.position.x, base_y, top.size.x, 8.0), WOOD)
	# Sombra índigo sobre los libros: la parte alta se pierde en la oscuridad.
	for i in 12:
		var a := 0.55 * (1.0 - float(i) / 12.0)
		draw_rect(Rect2(top.position.x, top.position.y + i * 6.0, top.size.x, 6.0), Color(WALL, a))
	draw_rect(Rect2(top.position.x, r.position.y - 6.0, top.size.x, 6.0), WOOD)


func _draw_side_walls(r: Rect2) -> void:
	draw_rect(Rect2(0, 0, r.position.x, RoomLayout.SCREEN.y), WALL)
	draw_rect(Rect2(r.end.x, 0, RoomLayout.SCREEN.x - r.end.x, RoomLayout.SCREEN.y), WALL)
	draw_rect(Rect2(0, r.end.y, RoomLayout.SCREEN.x, RoomLayout.SCREEN.y - r.end.y), BG)
	# Zócalo con brillo de borde.
	draw_line(Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), WOOD, 6.0)
	draw_line(Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), WOOD, 6.0)
	draw_line(Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), WOOD, 6.0)


func _draw_ink_seep(r: Rect2) -> void:
	# La tinta sube por el suelo desde los bordes de la sala.
	for i in 10:
		var a := 0.32 * (1.0 - float(i) / 10.0)
		var c := Color(0.03, 0.03, 0.06, a)
		var inset := i * 7.0
		draw_rect(Rect2(r.position.x + inset, r.end.y - 7.0 - inset, r.size.x - inset * 2.0, 7.0), c)
		draw_rect(Rect2(r.position.x + inset, r.position.y + inset, 7.0, r.size.y - inset * 2.0), c)
		draw_rect(Rect2(r.end.x - 7.0 - inset, r.position.y + inset, 7.0, r.size.y - inset * 2.0), c)
