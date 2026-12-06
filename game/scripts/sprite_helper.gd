class_name SpriteHelper
extends RefCounted

static var _cache: Dictionary = {}

static func tex(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]

static func atlas(path: String, index: int, cell_w: int = 16, cell_h: int = 16) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = tex(path)
	at.region = Rect2(index * cell_w, 0, cell_w, cell_h)
	return at

static func item_icon(idx: int) -> AtlasTexture:
	return atlas("res://assets/sprites/items.png", idx, 16, 16)

static func furniture_icon(idx: int) -> AtlasTexture:
	return atlas("res://assets/sprites/furniture.png", idx, 16, 16)

static func tile_icon(idx: int) -> AtlasTexture:
	return atlas("res://assets/sprites/tiles.png", idx, 16, 16)
