# Dead Town – HD Isometric Zombie Survival Tileset (FREE v1.2)

Environment kit for zombie / post-apocalyptic survival, base-building and tower-defense games.
2:1 isometric grid, every sprite at two sizes: **@256** (tile 256×128) and **@128** (tile 128×64). PNG with real transparency, soft contact shadows in the alpha.

## What's inside (210 sprites)
| Folder | Content |
|---|---|
| `buildings/` | suburban house + corner store, each **intact → damaged → ruined** (same footprint and anchor: swap in place) |
| `vehicles/` | abandoned car, burnt-out wreck, car flipped on its roof |
| `props/` | jersey barrier, loot crate closed / open, burning oil drum, water barrels, rubble pile, tyres, dumpster, bent street lamp |
| `barricades/` | **joinable walls**: wooden planks, sandbags, chain-link with barbed wire. 16 neighbour masks each + plank / chain-link gates |
| `camp/` | watchtower, army tent, spike barricade |
| `tiles/` | asphalt, sidewalk, dry grass, dirt, rubble, cracked lot + 98 **Wang-corner transitions** (sidewalk↔road kerbs, broken road edges, dirt, rubble…) + `ground_sheet.png` |
| `decals/` | dried stain, oil, crack, scorch, skid marks, litter + 8 road markings (centre lines, zebra crossings, stop lines, parking lines) |
| `icons/` | 12 survival items @128 / @64 |
| `fx/` | fire (loop), dark smoke (loop), collapse dust, sparks + 3 demo VFX (muzzle_flash, hit_flash, toxic_puddle): strips + single frames. The full set of 22 VFX is in LITE |
| `tiled/` | Tiled 1.10 tilesets (ground with corner terrain set, road marks, objects) + `sample_town_{128,256}.tmx` |
| `godot/` + `project.godot` | **Godot 4 TileSet** for both tile sizes: every sprite is a tile, corner terrains for the ground, side terrains for the 3 wall types, FX / VFX scenes and the sample town as an editable `TileMapLayer` demo (see "Godot 4 TileSet") |
| `demo/index.html` | playable demo, opens from disk: decay the town, draw walls that join by themselves |

## How to place things
- **Ground tiles**: diamond 256×128 (or 128×64). `anchor` = the diamond's south corner (bottom-centre of the image), like the objects. Tile edges overlap by half a pixel so no seams show. See `tiles/tiles.json`; every tile lists the terrain at its 4 corners.
- **Objects**: `anchor` in each category JSON = the **south corner of the footprint** (the corner nearest the camera), in image pixels. Draw the image at `screen(gx + footprint_w, gy + footprint_h) − anchor`. Sort by `gx + gy + (fw + fh) / 2`.
- All object images share a constant padding under the anchor (`contents.json → pad_below_anchor`), so engines that align sprites bottom-centre only need a fixed offset (Tiled: `objectalignment="bottom"` + `tileoffset`). Unity: pivot x = 0.5, y = pad / height.
- **Damage states**: `buildings/<group>_<intact|damaged|ruined>` (`damage_state` 0/1/2 in the JSON).
- **Walls**: for a wall cell, list its wall neighbours in n (y−1), e (x+1), s (y+1), w (x−1) order → piece `<type>_<letters>` (`<type>_post` when alone). Types join each other. Table in `contents.json → barricade_join`.
- **Decals** (`decal_*`): anchor = centre, draw flat after the ground. **Road markings** (`road_*`): same size and anchor as a ground tile, draw on top of the asphalt.
- **FX**: strips are one row of equal frames (`fx.json`: frames, fps, loop, anchor; VFX also have `blend` = normal | add and an optional additive `glow` layer drawn with the same frame and anchor). muzzle_flash points to +x: rotate / flip it to the gun direction. `fx_points` on a sprite = where its FX attaches, relative to its anchor.

## Godot 4 TileSet (new in v1.2)
The pack folder is a Godot project: open it in Godot, wait for the PNG import, press F5. Made and tested in **Godot 4.7.2**;
it uses `TileMapLayer`, so it needs **Godot 4.3 or newer**.

| File | What it is |
|---|---|
| `godot/tileset/dead_town_256.tres`, `dead_town_128.tres` | One isometric TileSet per tile size (Diamond Down, 256×128 or 128×64). **191 tiles**: every ground tile, 8 road markings, 6 decals, building, vehicle, prop, camp structure and barricade piece (icons and FX are not tiles). Each tile has custom data `name` (the sprite name from the JSON) and `kind` (the folder) |
| Terrain set "Ground" | **Match corners**, like the Wang corner tiles: asphalt, sidewalk, grass, dirt, rubble, lot (7 transition pairs). Every 2-terrain tile is in the set twice (centre = either terrain), so painting works in both directions |
| Terrain set "Barricades" | **Match sides**, one terrain per wall type (plank wall, sandbags, chain-link): paint a line of one type and the right piece of its 16 neighbour pieces (`plank_ns`, `plank_ne` …) is chosen for every cell. Gates (`*_gate_x`, `*_gate_y`) are plain tiles you place over a straight piece. Walls of one type join each other when painted; to join two different types, place the pieces by hand |
| `godot/demo/demo_256.tscn`, `demo_128.tscn` | The sample town from `tiled/` built from real `TileMapLayer` nodes you can keep painting: `Ground`, `RoadMarks` and `YSort/Objects` (Y Sort on). click = random FX, right-drag = pan, wheel = zoom |
| `godot/vfx/256/`, `godot/vfx/128/` | 7 effects as **drag-and-drop scenes** (`AnimatedSprite2D`, additive blend and glow layer already set, one-shot effects free themselves) plus their `SpriteFrames` `.tres`. Names are the `fx.json` keys, e.g. `fire`, `smoke`, `dust` |
| `godot/dead_town_tiles.gd` | `class_name DeadTownTiles`: `set_tile(layer, cell, "house_intact")`, `tile_name(layer, cell)`, `spawn_vfx(parent, "fire", pos)`, `vfx_names(256)`, `tileset(256)` |

**How the layers work:** ground tiles go in a plain `TileMapLayer` (pick a terrain in the TileMap panel's **Terrains** tab and
paint), road markings in a second layer above it. Godot draws the edge pieces inside the area you paint (a lone painted cell also
bends its direct neighbours); keep one row of a terrain between two others, since a cell with 3 terrains has no tile.

Buildings, vehicles, props, camp structures and barricades go in a `TileMapLayer` with **Y Sort Enabled**. An object tile is drawn so
its anchor (the south corner of its footprint) sits on the south corner of the cell you paint it on: paint an object on the
footprint's last cell `(x + w − 1, y + h − 1)`, so a 2×2 house painted on cell (5, 5) covers cells (4…5, 4…5). Each object
tile's Y-sort origin is its footprint centre, as the pack's depth rule says. Swap damage states in place with
`DeadTownTiles.set_tile($YSort/Objects, cell, "house_ruined")`.

**Name clash:** the ground tile `rubble` and the prop `rubble` have the same name in the pack's JSON. In the TileSet the ground
tile is called `ground_rubble` (its terrain is still "rubble"); the prop keeps `rubble`.

**Using the art in your own project:** copy the pack folder into it and **delete the copied `project.godot`** (Godot skips any
sub-folder that has its own `project.godot`, so nothing would import). All Godot files use relative paths, so the folder can live
anywhere in your project. `tiled/` and `demo/` carry a `.gdignore` so Godot does not import them.

Tested in **Godot 4.7.2**: fresh import with 0 errors and 920 automated checks pass: every tile and its texture in both TileSets; 28 ground paint tests (each of the 7 pairs both ways, as a 3×3 patch and as a single cell: no seam anywhere, painted cells get the painted terrain, cells 2+ tiles away stay as they were); 12 wall shapes (3 types × a bent line, a cross with T-junctions, a single post and a 2×2 square) that must give exactly the right neighbour pieces; every FX / VFX scene (frame count, frame size, glow layer); the demo town tile-for-tile against the Tiled sample (every ground, road-marking and object tile); the helper script. The pack folder was also copied into an empty project under another path (with its `project.godot` removed) and both TileSets, both demos and the helper still loaded. 

## License
Commercial and non-commercial use in your games, no attribution required (appreciated). Do not resell or redistribute the assets as an asset pack. See `LICENSE.txt`.

AI disclosure: the painted art was made with generative AI (Gemini) over our own grey-box guides. The grid, cutting, shadows, joinable walls, terrain transitions, road markings, FX, metadata, Tiled files and demo are hand-built in code.

## More
LITE version (more buildings, vehicles, wall types, a winter biome with its own Godot terrain set, 22 VFX, map editor) is on the same page.
Please rate the pack if it helps you!
