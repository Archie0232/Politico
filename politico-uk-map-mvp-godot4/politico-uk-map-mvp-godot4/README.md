# Politico – UK Map MVP (Godot 4)

This is a tiny starter slice you can open in **Godot 4**. It draws a simplified UK map (macro-regions), lets you click regions to see a tooltip with dummy support numbers, and runs a **dummy FPTP election**.

## How to run
1. Open Godot 4.
2. Create a new project (or open an empty one) and copy **/Scripts**, **/Scenes**, and **/Data** into the project root.
3. In **Project > Project Settings > Autoload**, add `Scripts/GameState.gd` as `GameState` (singleton).
4. Open `Scenes/Map.tscn` and press **Play**.

## Files
- `Data/uk_macro.geojson` – fake macro regions (rectangles). Swap for real GeoJSON/TopoJSON later with the same `properties: {id, name}`.
- `Data/regions.csv` – metadata (id, name, population, volatility).
- `Scenes/Map.tscn` – main scene with map loader.
- `Scenes/HUD.tscn` – tooltip and "Run Election" button.
- `Scenes/RegionNode.tscn` – region node definition.
- `Scripts/*` – GameState, MapLoader, RegionNode, HUD scripts.

## Next steps
- Replace `Data/uk_macro.geojson` with your processed UK regions.
- Hook in real support values and recoloring when support changes.
- Add a "Create Ad" button and per-turn tick to modify support.
