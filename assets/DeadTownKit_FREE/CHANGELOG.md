# Changelog

## v1.2 (2026-12)
- **Godot 4 TileSet**: `godot/tileset/dead_town_256.tres` and `_128.tres` hold all 191 ground, road-marking, decal, building, vehicle, prop, camp and barricade sprites as tiles. Corner terrain set for the ground (7 pairs, both paint directions) and a side terrain set with 3 wall types (plank wall, sandbags, chain-link).
- `godot/demo/demo_256.tscn` / `demo_128.tscn`: the sample town as editable `TileMapLayer`s (click = FX). Open the pack folder in Godot 4.3+ and press F5.
- `godot/vfx/`: 7 FX / VFX scenes with SpriteFrames, glow and additive blend set up.
- `godot/dead_town_tiles.gd` (`DeadTownTiles`): set / read tiles by name, spawn VFX.
- Tested in Godot 4.7.2. No sprite changed or renamed. The ground tile `rubble` is called `ground_rubble` in the TileSet (the prop keeps `rubble`).

## v1.1 (2026-11-20)
- + 3 demo VFX: muzzle_flash, hit_flash, toxic_puddle (blend + glow layer in fx.json), VFX gallery in the demo. The full set of 22 VFX is in LITE. Nothing removed.

## v1.0 (2026-11-17)
- First release: 2 buildings × 3 damage states, 3 wrecked vehicles, 9 props, 3 joinable wall types (16 masks each) + 4 gates,
  3 camp structures, 6 ground tiles + 98 Wang-corner transitions (with kerbs), 6 ground decals + 8 road markings, 12 item icons,
  4 FX flipbooks, Tiled tilesets + sample map, playable browser demo.
