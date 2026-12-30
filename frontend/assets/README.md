# FUNDORA Assets

Shared static assets for FUNDORA.

## Structure
- `images/` — Raster/vector images and illustrations.
- `icons/` — App and UI icons.
- `fonts/` — Custom typography files.
- `data/` — Bundled static configuration and seed JSON (`app_config.json`).

Root `assets/` is the single source of truth; CMake provides a `sync_assets` target to copy these into `frontend/assets/` for Flutter bundling.
