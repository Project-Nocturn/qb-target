# qb-target (ContextMenu Wrapper)

This script is a **wrapper (adapter)** designed to replace the original `qb-target` while utilizing the **ContextMenu** menu system. It allows all your existing scripts that use `qb-target` to function perfectly without modifying a single line of their code.

## 🚀 Features

- **Full Compatibility**: Supports all classic exports (`AddTargetModel`, `AddBoxZone`, `AddTargetEntity`, etc.).
- **Secure**: Protection against native crashes (via `pcall`) if a targeted entity is invalid or if a third-party script contains errors.
- **Precise Zoning**: Full integration with `PolyZone` for interaction zones (Box, Circle, Poly, Combo).
- **Dynamic Labels**: Automatic resolution of missing or dynamic texts (`MISSING_TEXT`).
- **Default Interactions**: Includes all classic QBCore interactions (vehicles, invoices, trunks, animations) via the `client/defaults.lua` file.

## 🛠️ Installation

1. Go to your `[qb]` resources folder.
2. Delete (or backup elsewhere) your old `qb-target` folder.
3. Place this new `qb-target` folder in its place.
4. Ensure the `ContextMenu` resource is started **before** `qb-target` in your `server.cfg`.

```asterisk
ensure ContextMenu
ensure qb-target
```

## 📋 Supported Exports

The wrapper exposes the following functions to remain compatible with third-party scripts:

- `AddTargetEntity(entities, parameters)`
- `AddTargetModel(models, parameters)`
- `AddTargetBone(bones, parameters)`
- `AddBoxZone(name, coords, length, width, options, targetOptions)`
- `AddCircleZone(name, coords, radius, options, targetOptions)`
- `AddPolyZone(name, points, options, targetOptions)`
- `AddGlobalPed(options)`
- `AddGlobalVehicle(options)`
- `AddGlobalObject(options)`
- `AddGlobalPlayer(options)`
- `RemoveZone(name)`
- `RemoveTargetModel(models)`

## 💡 How It Works

The wrapper intercepts requests to create targets and stores them in memory. When a player opens the `ContextMenu` menu (right-click), the wrapper analyzes the targeted entity, calculates the distance, checks permissions (Job, Gang, Items), and dynamically generates the corresponding menu.

## ⚠️ Technical Notes

- **Dependencies**: Requires `qb-core`, `PolyZone`, and `ContextMenu`.
https://github.com/Kiminaze/ContextMenu
https://github.com/qbcore-framework/qb-core
https://github.com/mkafrin/PolyZone

- **Performance**: Proximity and visibility calculations are optimized to run only when the menu is opened.

---
*Developed for Nocturn RP Server*
