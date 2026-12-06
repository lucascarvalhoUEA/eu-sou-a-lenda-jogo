class_name WorldBuilder
extends RefCounted

const MAP_W := 70
const MAP_H := 48
const TS := 16

static func build_world(root: Node2D) -> Dictionary:
	var tiles_tex := SpriteHelper.tex("res://assets/sprites/tiles.png")
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TS, TS)
	tileset.add_physics_layer(0)
	tileset.set_physics_layer_collision_layer(0, 2)
	tileset.set_physics_layer_collision_mask(0, 1 | 4 | 8)

	var source := TileSetAtlasSource.new()
	source.texture = tiles_tex
	source.texture_region_size = Vector2i(TS, TS)
	for i in range(20):
		source.create_tile(Vector2i(i, 0))
	tileset.add_source(source, 0)

	for i in [12, 13, 14]:
		var td := source.get_tile_data(Vector2i(i, 0), 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
		]))

	var ground := TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.tile_set = tileset
	root.add_child(ground)

	var walls := TileMapLayer.new()
	walls.name = "WallLayer"
	walls.tile_set = tileset
	walls.z_index = 2
	root.add_child(walls)

	# 1. Preenche grama/mato base
	for y in range(MAP_H):
		for x in range(MAP_W):
			var r := (x * 73856093 ^ y * 19349663) & 255
			var g_idx := 0 if r < 160 else (1 if r < 230 else 2)
			ground.set_cell(Vector2i(x, y), 0, Vector2i(g_idx, 0))

	# 2. Rua Cimarron (horizontal Y=23..26) + Avenida Oeste/Compton (vertical X=34..37)
	for x in range(MAP_W):
		for y in range(23, 27):
			var tid := 4
			if y == 24 and x % 4 < 2:
				tid = 6
			elif (x * 17 + y * 31) % 19 == 0:
				tid = 5
			ground.set_cell(Vector2i(x, y), 0, Vector2i(tid, 0))
		ground.set_cell(Vector2i(x, 22), 0, Vector2i(8, 0))
		ground.set_cell(Vector2i(x, 27), 0, Vector2i(8, 0))

	for y in range(MAP_H):
		for x in range(34, 38):
			var tid := 4
			if x == 35 and y % 4 < 2 and (y < 23 or y > 26):
				tid = 7
			ground.set_cell(Vector2i(x, y), 0, Vector2i(tid, 0))
		if y < 22 or y > 27:
			ground.set_cell(Vector2i(33, y), 0, Vector2i(8, 0))
			ground.set_cell(Vector2i(38, y), 0, Vector2i(8, 0))

	# 3. Casa de Robert Neville (X=12..28, Y=10..21)
	_rect_floor(ground, 12, 10, 28, 21, 9) # piso de madeira
	_rect_floor(ground, 18, 10, 22, 15, 10) # laboratório azulejado
	_rect_floor(ground, 23, 10, 28, 15, 11) # garagem suja
	_rect_walls(walls, 12, 10, 28, 21, 13, [Vector2i(21, 21), Vector2i(25, 21), Vector2i(17, 10)])
	# Paredes internas com passagens
	_line_wall(walls, 17, 10, 17, 20, 13, [Vector2i(17, 13), Vector2i(17, 18)])
	_line_wall(walls, 22, 10, 22, 20, 13, [Vector2i(22, 13), Vector2i(22, 18)])
	_line_wall(walls, 12, 15, 28, 15, 13, [Vector2i(15, 15), Vector2i(20, 15), Vector2i(25, 15)])

	# Estufa de alho nos fundos (X=14..21, Y=5..9)
	_rect_floor(ground, 14, 5, 21, 9, 3)
	for gx in range(15, 21, 2):
		for gy in range(6, 9):
			ground.set_cell(Vector2i(gx, gy), 0, Vector2i(15, 0))

	# 4. Casas incendiadas vizinhas (X=4..10, Y=14..20)
	_rect_floor(ground, 4, 14, 10, 20, 11)
	_rect_walls(walls, 4, 14, 10, 20, 14, [Vector2i(7, 20), Vector2i(10, 17)])

	# 5. Vala de Fogo (X=4..9, Y=4..9)
	_rect_floor(ground, 4, 4, 9, 9, 3)
	_rect_floor(ground, 5, 5, 8, 8, 16)

	# 6. Casa de Ben Cortman (X=41..51, Y=11..21)
	_rect_floor(ground, 41, 11, 51, 21, 9)
	_rect_walls(walls, 41, 11, 51, 21, 12, [Vector2i(46, 21)])

	# 7. Mercado Podre / Sears (X=42..61, Y=29..41)
	_rect_floor(ground, 42, 29, 61, 41, 10)
	_rect_walls(walls, 42, 29, 61, 41, 12, [Vector2i(48, 29), Vector2i(56, 29)])
	_line_wall(walls, 52, 30, 52, 40, 12, [Vector2i(52, 35)])

	# 8. Cemitério & Cripta de Virgínia (X=54..66, Y=4..18)
	_rect_floor(ground, 54, 4, 66, 18, 0)
	for gy in [6, 10, 14]:
		for gx in [55, 58]:
			ground.set_cell(Vector2i(gx, gy), 0, Vector2i(18, 0))
	# Cripta de Mármore (X=60..65, Y=6..12)
	_rect_floor(ground, 60, 6, 65, 12, 19)
	_rect_walls(walls, 60, 6, 65, 12, 12, [Vector2i(60, 9)])

	# 9. Terreno Arborizado (X=3..28, Y=29..44)
	for ty in range(30, 44, 3):
		for tx in range(4, 28, 4):
			if ((tx + ty) % 5) != 0:
				ground.set_cell(Vector2i(tx, ty), 0, Vector2i(3, 0))

	# Árvores grandes (com colisão de tronco)
	var tree_coords := [
		Vector2i(6, 31), Vector2i(12, 33), Vector2i(19, 31), Vector2i(24, 35),
		Vector2i(7, 38), Vector2i(15, 40), Vector2i(22, 41), Vector2i(27, 31),
		Vector2i(63, 15), Vector2i(55, 17), Vector2i(31, 7)
	]
	for idx in range(tree_coords.size()):
		var tc: Vector2i = tree_coords[idx]
		var sp := Sprite2D.new()
		sp.texture = SpriteHelper.tex("res://assets/sprites/trees.png")
		sp.hframes = 2
		sp.frame = 1 if idx % 3 == 0 else 0
		sp.position = _tile_center(tc.x, tc.y) - Vector2(0, 8)
		sp.z_index = 4
		root.add_child(sp)
		_add_static_box(root, _tile_center(tc.x, tc.y), Vector2(10, 10))

	# Carros na Rua Cimarron (incluindo o jipe/carro de Neville e destroços)
	var cars := [
		{"pos": Vector2i(25, 22), "frame": 1}, # Jipe/carro perto da garagem
		{"pos": Vector2i(39, 24), "frame": 2}, # Carro batido/enferrujado
		{"pos": Vector2i(50, 26), "frame": 0}, # Carro vermelho abandonado
	]
	for c in cars:
		var csp := Sprite2D.new()
		csp.texture = SpriteHelper.tex("res://assets/sprites/cars.png")
		csp.hframes = 4
		csp.frame = c.frame
		csp.position = _tile_center(c.pos.x, c.pos.y)
		csp.z_index = 3
		root.add_child(csp)
		_add_static_box(root, csp.position, Vector2(28, 12))

	# Bordas invisíveis do mundo
	_add_static_box(root, Vector2(MAP_W * TS * 0.5, -8), Vector2(MAP_W * TS, 16))
	_add_static_box(root, Vector2(MAP_W * TS * 0.5, MAP_H * TS + 8), Vector2(MAP_W * TS, 16))
	_add_static_box(root, Vector2(-8, MAP_H * TS * 0.5), Vector2(16, MAP_H * TS))
	_add_static_box(root, Vector2(MAP_W * TS + 8, MAP_H * TS * 0.5), Vector2(16, MAP_H * TS))

	return {
		"ground": ground,
		"walls": walls,
	}

static func _rect_floor(tm: TileMapLayer, x0: int, y0: int, x1: int, y1: int, tid: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			tm.set_cell(Vector2i(x, y), 0, Vector2i(tid, 0))

static func _rect_walls(tm: TileMapLayer, x0: int, y0: int, x1: int, y1: int, tid: int, gaps: Array) -> void:
	for x in range(x0, x1 + 1):
		if not gaps.has(Vector2i(x, y0)):
			tm.set_cell(Vector2i(x, y0), 0, Vector2i(tid, 0))
		if not gaps.has(Vector2i(x, y1)):
			tm.set_cell(Vector2i(x, y1), 0, Vector2i(tid, 0))
	for y in range(y0, y1 + 1):
		if not gaps.has(Vector2i(x0, y)):
			tm.set_cell(Vector2i(x0, y), 0, Vector2i(tid, 0))
		if not gaps.has(Vector2i(x1, y)):
			tm.set_cell(Vector2i(x1, y), 0, Vector2i(tid, 0))

static func _line_wall(tm: TileMapLayer, x0: int, y0: int, x1: int, y1: int, tid: int, gaps: Array) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if not gaps.has(Vector2i(x, y)):
				tm.set_cell(Vector2i(x, y), 0, Vector2i(tid, 0))

static func _tile_center(tx: int, ty: int) -> Vector2:
	return Vector2(tx * TS + TS * 0.5, ty * TS + TS * 0.5)

static func _add_static_box(root: Node, pos: Vector2, sz: Vector2) -> void:
	var sb := StaticBody2D.new()
	sb.collision_layer = 2
	sb.collision_mask = 1 | 4 | 8
	sb.position = pos
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = sz
	col.shape = rect
	sb.add_child(col)
	root.add_child(sb)
