extends RefCounted
## The start for TileMapDual: a picture of 4 x 4 tiles painted by code, and the TileSet that joins them. Yours now: change it.
## `tile_set()` takes this picture, `tile_set(load("res://art/ground.png"))` a drawn one of 64 x 64 px in the same order.
## Which tile lies where: ORDER[mask]. The mask adds up the corners that are rock: 1 top left, 2 top right, 4 bottom left, 8 bottom right.
## So 15 tiles are drawn and the place 0,3 stays empty. This is the order the add-on calls "Standard".

const ORDER: Array[Vector2i] = [Vector2i(0, 3), Vector2i(3, 3), Vector2i(0, 2), Vector2i(1, 2), Vector2i(0, 0), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 1), Vector2i(1, 3), Vector2i(0, 1), Vector2i(1, 0), Vector2i(2, 2), Vector2i(3, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1)]
const CORNERS: Array[TileSet.CellNeighbor] = [TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER]
const FULL: Vector2i = Vector2i(2, 1)                  # the tile to paint a level with: set_cell(cell, 0, FULL)
const PX: int = 16
const ROCK: Array[Color] = [Color("4a4f73"), Color("565c85"), Color("7fd07a"), Color("2b2e47")]      # two of the inside, the grass on top, the rim


static func tile_set(texture: Texture2D = null) -> TileSet:
	var out := TileSet.new()
	out.tile_size = Vector2i(PX, PX)
	out.add_physics_layer()
	out.add_terrain_set()
	out.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS)
	out.add_terrain(0)                                 # terrain 0: nothing
	out.add_terrain(0)                                 # terrain 1: rock
	var source := TileSetAtlasSource.new()
	source.texture = texture if texture != null else ImageTexture.create_from_image(picture())
	source.texture_region_size = Vector2i(PX, PX)
	out.add_source(source, 0)
	for mask in 16:
		source.create_tile(ORDER[mask])
		var tile := source.get_tile_data(ORDER[mask], 0)
		tile.terrain_set = 0
		for i in 4:
			tile.set_terrain_peering_bit(CORNERS[i], mask >> i & 1)
	source.get_tile_data(ORDER[0], 0).terrain = 0
	var full := source.get_tile_data(FULL, 0)
	full.terrain = 1
	full.add_collision_polygon(0)                      # only the full tile is solid: the painted cells are the walls, the tiles between them only picture
	var half := PX / 2.0
	full.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))
	return out


static func picture() -> Image:
	var image := Image.create_empty(PX * 4, PX * 4, false, Image.FORMAT_RGBA8)
	for mask in range(1, 16):
		for y in PX:
			for x in PX:
				var at := Vector2(x + 0.5, y + 0.5) / PX
				if not _inside(mask, at):
					continue
				var colour := ROCK[int((x * 7 + y * 13) % 11 <= 1)]
				if not _inside(mask, at - Vector2(0, 3.0 / PX)):
					colour = ROCK[2]
				elif [Vector2(0, 2), Vector2(2, 0), Vector2(-2, 0)].any(func(by: Vector2) -> bool: return not _inside(mask, at + by / PX)):
					colour = ROCK[3]
				image.set_pixelv(ORDER[mask] * PX + Vector2i(x, y), colour)
	return image


static func _inside(mask: int, at: Vector2) -> bool:
	return lerpf(lerpf(mask & 1, mask >> 1 & 1, at.x), lerpf(mask >> 2 & 1, mask >> 3 & 1, at.x), at.y) > 0.5
