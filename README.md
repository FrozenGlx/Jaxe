# jaxe

An Xbox Series compatibility layer for Windows, tuned for AMD Radeon cards (RX 6000 and newer).

**Download:** [latest release](https://git.gtahub.st/MrEikka/jaxe/releases/latest). Unpack into a new folder, run
`jaxe Launcher.cmd`, pick your own copy's folder, choose your graphics card's profile (yours is marked) and press Play. The first start compiles
shaders once (a progress bar shows it).

No game files are included. Licensed under the GNU General Public License v3.0 or later (see LICENSE); a modified
version of GPL-3.0 code. Bundled third-party parts keep their own licences (Intel XeSS, AMD FidelityFX, OptiScaler, the mod menu, VI-Ultrawide by PicaroDL in `crates/jaxe-ultrawide`, MIT).

## Steam Input API

Jaxe already reads gamepads through SDL3. Standard Jaxe builds also include an
optional native Steam Input action backend named `steam-controller-support`. It is selected
from the launcher Controls menu and falls back to SDL3/XInput if Steam is
unavailable.

Build with:

```powershell
cargo build --release -p jaxe
```

The build places `steam_api64.dll` and `steam-controller-support\steam-controller-support.vdf` beside
`jaxe.exe`. Keep both in the installed package. Launch Jaxe through Steam and
select **Steam Controller Support** under **System → Game window and input**.
The build also exposes `steam-controller-support\install-steam-controller-support.cmd` for an existing Jaxe
folder. It updates the installed launcher and configuration, and backs up the
previous `bin\jaxe.exe` before replacing it. Build from the same source revision
as the installation you intend to patch. Steam must be running at the same user
and privilege level as Jaxe.
The backend defaults to Valve's SpaceWar sample App ID `480` for local
experimentation; override it with `JAXE_STEAM_APP_ID` if you have a registered
app. You can point to another local action manifest with
`JAXE_STEAM_ACTION_MANIFEST`. Builds without Steam Input are still available
with `--no-default-features`.

The bundled manifest exposes a `GameControls` action set with movement/look
sticks, triggers, and the standard Xbox button set. The current Rust Steamworks
binding does not expose Steam Input vibration calls, so this backend has no
rumble; the default SDL3/XInput path retains its existing rumble support.
SpaceWar's ID is for development experiments, not a distributable Jaxe app
identity. A published Jaxe app should use its own Steamworks App ID and its own
Steamworks action configuration.
