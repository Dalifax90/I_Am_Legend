class_name DeadTownTiles
extends RefCounted
## Dead Town FREE - helpers for code-driven maps. Every tile in the TileSet carries custom data "name"
## (the sprite name from data/*.json, without @size) and "kind" (tiles, buildings, props, crops, fence ...).
##
##   var ts := DeadTownTiles.tileset(256)              # or 128
##   DeadTownTiles.set_tile($Objects, Vector2i(4, 6), "barn_closed")
##   DeadTownTiles.tile_name($Objects, Vector2i(4, 6))  # -> "barn_closed"
##   DeadTownTiles.toggle_state($Objects, Vector2i(4, 6))  # -> "barn_open" (packs with _on/_off, _open/_closed tiles)
##   DeadTownTiles.spawn_vfx(self, "vfx_coin_pop", $Ground.map_to_local(cell))
##
## Objects (buildings, props, crops, nature) are drawn so their ground point (south corner of the footprint)
## sits on the south corner of the cell you set them on; fence pieces sit on the cell centre.
## Turn y_sort_enabled on for object layers.

static var _ids := {}


static func _dir() -> String:
	return (DeadTownTiles as Script).resource_path.get_base_dir()


## variant "" = the base TileSet; packs with a season variant also ship e.g. tileset(256, "winter"),
## which has the same tile ids, so `layer.tile_set = DeadTownTiles.tileset(256, "winter")` re-skins a whole map.
static func tileset(tile_width: int = 256, variant: String = "") -> TileSet:
	var v := (variant + "_") if variant != "" else ""
	var path := _dir().path_join("tileset/dead_town_%s%d.tres" % [v, tile_width])
	if not ResourceLoader.exists(path):
		push_warning("DeadTownTiles: no TileSet " + path.get_file())
		return null
	return load(path)


## Source id of the tile called `name` in `ts` (-1 when missing).
static func source_id(ts: TileSet, tile: String) -> int:
	var key := ts.get_instance_id()
	if not _ids.has(key):
		var d := {}
		for i in ts.get_source_count():
			var sid := ts.get_source_id(i)
			var src := ts.get_source(sid) as TileSetAtlasSource
			if src and src.has_tile(Vector2i.ZERO):
				d[src.get_tile_data(Vector2i.ZERO, 0).get_custom_data("name")] = sid
		_ids[key] = d
	return _ids[key].get(tile, -1)


static func set_tile(layer: TileMapLayer, cell: Vector2i, tile: String) -> bool:
	var sid := source_id(layer.tile_set, tile)
	if sid < 0:
		push_warning("DeadTownTiles: no tile named " + tile)
		return false
	layer.set_cell(cell, sid, Vector2i.ZERO)
	return true


static func tile_name(layer: TileMapLayer, cell: Vector2i) -> String:
	var sid := layer.get_cell_source_id(cell)
	if sid < 0:
		return ""
	var src := layer.tile_set.get_source(sid) as TileSetAtlasSource
	return src.get_tile_data(Vector2i.ZERO, 0).get_custom_data("name")


## Switch the tile on `cell` to its other state by name: _on <-> _off, _open <-> _closed
## (e.g. "tv_off" -> "tv_on", "sconce_on_y" -> "sconce_off_y"); the alternative tile is kept.
## Returns the new name, or "" when the tile has no other state in this TileSet.
static func toggle_state(layer: TileMapLayer, cell: Vector2i) -> String:
	var parts := tile_name(layer, cell).split("_")
	var other := {"on": "off", "off": "on", "open": "closed", "closed": "open"}
	for i in range(parts.size() - 1, 0, -1):
		if other.has(parts[i]):
			parts[i] = other[parts[i]]
			var n := "_".join(parts)
			var sid := source_id(layer.tile_set, n)
			if sid < 0:
				return ""
			layer.set_cell(cell, sid, Vector2i.ZERO, layer.get_cell_alternative_tile(cell))
			return n
	return ""


## Instance a VFX scene (godot/vfx/<tw>/<name>.tscn) at `pos` under `parent`. One-shot effects free themselves.
static func spawn_vfx(parent: Node, vfx: String, pos: Vector2, tile_width: int = 256) -> Node2D:
	var scene := load(_dir().path_join("vfx/%d/%s.tscn" % [tile_width, vfx])) as PackedScene
	if scene == null:
		push_warning("DeadTownTiles: no VFX named " + vfx)
		return null
	var n := scene.instantiate() as Node2D
	n.position = pos
	parent.add_child(n)
	return n


## Names of the VFX shipped at this tile size.
static func vfx_names(tile_width: int = 256) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(_dir().path_join("vfx/%d" % tile_width)):
		if f.ends_with(".tscn"):
			out.append(f.get_basename())
		elif f.ends_with(".tscn.remap"):
			out.append(f.trim_suffix(".tscn.remap"))
	return out
