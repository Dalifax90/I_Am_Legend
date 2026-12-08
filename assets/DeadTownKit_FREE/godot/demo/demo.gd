extends Node2D
## Demo for the pack's Godot 4 TileSet. Every map below is made of plain TileMapLayer nodes:
## open this scene in the editor, select a layer and paint with the TileMap panel (Terrains tab for autotile).
## S = next example map, W = next TileSet variant (e.g. winter), N = night (lights on), click = play a random VFX on the clicked cell.

@export var tile_width := 256
@export var night_swaps: Dictionary = {}
@export var vfx_names: PackedStringArray = []
## TileSet variants with the same tile ids (e.g. summer, winter): W swaps every layer to the next one.
@export var tilesets: Array[TileSet] = []
var _ts_index := 0

var _map_index := 0
var _night := false


func _maps() -> Array:
	return get_tree().get_nodes_in_group("example_map").filter(func(n): return is_ancestor_of(n))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_S:
				var maps := _maps()
				if maps.size() > 1:
					maps[_map_index].visible = false
					_map_index = (_map_index + 1) % maps.size()
					maps[_map_index].visible = true
			KEY_W:
				if tilesets.size() > 1:
					_ts_index = (_ts_index + 1) % tilesets.size()
					for layer in find_children("*", "TileMapLayer", true, false):
						layer.tile_set = tilesets[_ts_index]
			KEY_N:
				if not night_swaps.is_empty():
					_night = not _night
					$Night.color = Color(0.55, 0.6, 0.85) if _night else Color(1, 1, 1)
					for m in _maps():
						_swap_tiles(m, night_swaps if _night else _inverse(night_swaps))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_play_vfx(get_global_mouse_position())


func _inverse(d: Dictionary) -> Dictionary:
	var r := {}
	for k in d:
		r[d[k]] = k
	return r


## Swap tiles by name on every y-sorted object layer of a map (e.g. farmhouse_day -> farmhouse_lit).
func _swap_tiles(map_node: Node, swaps: Dictionary) -> void:
	for layer in map_node.find_children("*", "TileMapLayer", true, false):
		var ts: TileSet = layer.tile_set
		var by_name := {}
		for i in ts.get_source_count():
			var sid := ts.get_source_id(i)
			var src := ts.get_source(sid) as TileSetAtlasSource
			if src and src.has_tile(Vector2i.ZERO):
				by_name[src.get_tile_data(Vector2i.ZERO, 0).get_custom_data("name")] = sid
		for cell in layer.get_used_cells():
			var src := ts.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
			var n: String = src.get_tile_data(Vector2i.ZERO, 0).get_custom_data("name")
			if swaps.has(n) and by_name.has(swaps[n]):
				layer.set_cell(cell, by_name[swaps[n]], Vector2i.ZERO)


func _play_vfx(world_pos: Vector2) -> void:
	if vfx_names.is_empty():
		return
	var maps := _maps()
	var ground := maps[_map_index].get_node_or_null("Ground") as TileMapLayer
	if ground == null:  # packs whose first layer has another name (e.g. "Floor")
		ground = maps[_map_index].get_child(0) as TileMapLayer
	var cell := ground.local_to_map(ground.to_local(world_pos))
	var dir: String = get_script().resource_path.get_base_dir().path_join("../vfx/%d" % tile_width).simplify_path()
	var scene := load(dir.path_join(vfx_names[randi() % vfx_names.size()] + ".tscn")) as PackedScene
	if scene == null:
		return
	var fx := scene.instantiate()
	fx.position = ground.to_global(ground.map_to_local(cell))
	fx.z_index = 10
	add_child(fx)
