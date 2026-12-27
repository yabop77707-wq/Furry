# Pawperty Mayhem

A small, original fan-made 3D destruction sandbox prototype inspired by the broad idea of playful city-smashing games. It is not an official Pawperty Damage port and does not include that game's proprietary assets.

## Run
1. Install **Godot 4.3 or newer**.
2. Open this folder with Godot using **Import** and select `project.godot`.
3. Press **F6** or **F5** to run.

## Controls
- **WASD / Arrow keys** — move
- **Space** — jump
- **F** — smash nearby buildings
- On-screen buttons — touch controls for Android-sized screens

## Prototype features
- Procedurally generated low-poly city blocks
- Original placeholder fox-like furry character made from 3D primitives
- Buildings take several hits and collapse into physics debris
- Keyboard and on-screen touch controls

## Android export
Install the Android build template and configure the Android SDK in Godot Editor → Editor Settings → Export → Android. Then add an Android export preset and export an APK. This repository does not yet include a signed release APK.

## License
Prototype code: MIT. Replace placeholder geometry and materials with original assets before publishing.

## Build APK using GitHub Actions

1. Open the **Actions** tab in this repository.
2. Select **Build Android APK** and tap **Run workflow** (or wait for a push to main).
3. Open the completed workflow run.
4. Under **Artifacts**, download **PawpertyMayhem-Android** and unzip it to get `PawpertyMayhem.apk`.

The workflow uses a hosted Linux runner and Godot CI image. The APK is a debug build for testing, not a Play Store release. If the workflow fails, open the run's logs to see the export error.
