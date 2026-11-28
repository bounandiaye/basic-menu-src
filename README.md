# Basic Menu (src)

Story-mode menu for GTA VI on a jailbroken PS5.

**Released 26 November 2026. Early work in progress: expect bugs.**

> **No longer being developed.** I won't be continuing this project. There will be no further updates, fixes or support. The source stays up as it is, so you can build on it under the terms below.

![Menu](images/menu.png)

## Status

- Tested on **PS5 firmware 7.40 only**. Other firmwares are untested.
- Game version **PPSA38500 01.002.001 only**. Any other version is detected and the menu turns its options off.
- Story mode only. The options lock themselves while the console can reach PSN.
- The menu is very buggy at the moment. Options may not work, may stop working, or may crash the game. Save often.

## Features

| Page      | Options                                                                                   |
|-----------|-------------------------------------------------------------------------------------------|
| Self      | God mode (incl. no fall death), super jump (Square), no-clip fly (hold L3), heal, wanted level, never wanted |
| Vehicle   | Spawn any of 250+ vehicles (in-game names), vehicle god mode, speed boost, vehicle jump, engine on / off, open / close doors and parts |
| Teleport  | Forward / up, save locations and go back to them (works in a vehicle too)                 |
| Locations | 1,100+ named places from the game's place-name table                                      |
| World     | Set hour, freeze time, next weather                                                       |
| Weather   | Any of the 168 weather types                                                              |
| Fun       | Explosions, clone yourself, meteor shower, black hole, explode all vehicles, kill all peds, delete nearby vehicles / peds |
| Money     | Fill stash, fill cash on hand                                                             |
| Items     | Give any item from the game's give table (weapons and more)                               |
| Credits   | Developer, Discord, Ko-fi                                                                 |

## Controls

| Button       | Action                       |
|--------------|------------------------------|
| R3 + Right   | Open menu                    |
| Up / Down    | Move                         |
| Cross        | Select                       |
| Left / Right | Change value                 |
| Circle       | Back / close                 |

## What you need

### On the PC (Windows 10 / 11)

| What | Used for | Where to get it |
|------|----------|-----------------|
| **Prospero (PS5) SDK 4.000** | The compiler (`prospero-clang`), the headers (`kernel.h`, `pad.h`, `video_out.h`, ...) and the stub libraries the menu links against | Sony's official PS5 SDK, available to licensed PlayStation developers through PlayStation Partners. It is not included in or linked from this repository. Other SDK versions have not been tried. |
| **Git for Windows** | `git`, plus **Git Bash**, which runs `build.sh` | https://git-scm.com/download/win (default install options are fine) |
| **Fake-sign tool (`make_fself.exe`)** | Turns the built `.prx` into the signed `.sprx` the console loads | A PS4/PS5 homebrew "make fself" tool. Put it at `tools/make_fself.exe`. It must take `make_fself.exe input.prx output.sprx`. Not included. |
| **FTP client** | Copying the menu to the console | FileZilla (https://filezilla-project.org) or WinSCP (https://winscp.net) |
| Editor (optional) | Editing the source | VS Code (https://code.visualstudio.com) or Visual Studio |

### On the console

| What | Notes |
|------|-------|
| **PS5 on firmware 7.40** | The only firmware this has been tested on. |
| **Jailbreak + HEN with FTP** | e.g. etaHEN (https://github.com/etaHEN/etaHEN). Its FTP server is what you copy the menu over with. |
| **GTA VI, PPSA38500, version 01.002.001** | Your own copy. Any other version is detected and the menu switches its options off. |
| **A PRX plugin loader** | Something that loads a `.prx` into the running game. Not included. An example setup is under [Loading it](#5-loading-it-into-the-game). |

## Setting it up

### 1. Install the PC tools

1. Install **Git for Windows** with the default options.
2. Install the **Prospero SDK** so the compiler ends up here:

   `C:\Program Files (x86)\SCE\Prospero SDKs\4.000\host_tools\bin\prospero-clang.exe`

   If your SDK is somewhere else, set an environment variable that points to the SDK folder (the one with `host_tools` and `target` in it):

   `setx PROSPERO_SDK "D:\path\to\Prospero SDKs\4.000"`

   Then open a new terminal so the new value is picked up.
3. Put your fake-sign tool at `tools\make_fself.exe` inside this repository. Make the `tools` folder if it isn't there.

### 2. Get the source

```
git clone https://github.com/OnlyMoisties/basic-menu-src.git
cd basic-menu-src
```

The repository is private. You need to be given access, and git must be logged in to that GitHub account. GitHub CLI (`gh auth login`, https://cli.github.com) is the easiest way to log in.

### 3. Build

Double-click **`build.bat`**, or run this in Git Bash from the repository folder:

```
./build.sh
```

Output:

| File | What it is |
|------|------------|
| `out/BasicMenu.sprx` | **The one to load.** Signed with `tools/make_fself.exe`. |
| `out/BasicMenu.prx` | Same menu, unsigned. |
| `out/obj/` | Object files. Delete this folder to force a full rebuild. |

If the build fails:

| Message | Fix |
|---------|-----|
| `Prospero SDK not found at: ...` | The SDK isn't at the default path. Set `PROSPERO_SDK` (step 1) and open a new terminal. |
| `kernel.h` / `pad.h` not found | `PROSPERO_SDK` points at the wrong folder. It must be the folder that contains `target\include`. |
| `undefined symbol` when linking | A stub library is missing from the SDK's `target\lib`, or you added a new SDK call. Add its `-l..._stub_weak` library to the link line in `build.sh`. |
| `tools/make_fself.exe not found` | The `.prx` built but wasn't signed. Add the tool (step 1) and build again. |
| `bash` is not recognised (build.bat) | Git for Windows isn't installed, or isn't in `C:\Program Files\Git`. |

### 4. Copy it to the console

1. Run your jailbreak and HEN, and make sure its FTP server is on.
2. Connect your FTP client to the PS5's IP address. etaHEN's FTP port is `1337`; check your HEN for its port.
3. Copy `out/BasicMenu.sprx` to wherever your loader expects it (see below). It can keep the `.sprx` name or be renamed to `.prx`; the file is the same.

Only replace the file while the game is **closed**. Overwriting a module the game has loaded can crash the console.

The menu makes `/data/BasicMenu/` by itself the first time it runs.

### 5. Loading it into the game

Your loader needs to load the file into **PPSA38500**. One working example is the ARISE plugin loader for etaHEN:

1. Copy the menu to `/data/PluginLoader/BasicMenu.prx`.
2. Create `/data/PluginLoader/PluginLoader.ini` with:

   ```
   [PPSA38500]
   BasicMenu.prx
   game_thread_loader = true
   lightweight_monitor = true
   delay = 120
   ```

   Lines without `=` are the PRX files to load. They are looked up in `/data/PluginLoader/`.
3. ARISE won't load anything unless `/data/bluesphere/bluesphere.txt` exists. Any non-empty text file works.
4. Turn the ARISE plugin on in etaHEN.

If you already use a loader for other games, add a `[PPSA38500]` section to it instead of replacing it.

### 6. Use it

1. Start GTA VI and load into **story mode**.
2. When it's in, the console shows **"Basic Menu loaded - R3 + Right to open"**.
3. Press **R3 + Right** to open the menu.

Other messages:

| Message | Meaning |
|---------|---------|
| `Basic Menu: unsupported game version` | The game isn't 01.002.001. The menu stays off. |
| `Basic Menu: game not found` | The menu was loaded into something other than GTA VI. |
| Options do nothing | The console can reach PSN. The options lock themselves while online, so disconnect from the internet or sign out. |

If something goes wrong, the log is at `/data/BasicMenu/menu.log`. Saved locations are in `/data/BasicMenu/locations.txt`.

The prebuilt `.prx` in Releases is provided as-is and still needs a loader.

## Source layout

| File                      | What it does                                                        |
|---------------------------|---------------------------------------------------------------------|
| `build.sh`, `build.bat`   | Build scripts (see [Build](#3-build))                               |
| `main.cpp`                | Module entry, startup, main loop                                    |
| `GotHook.*`               | Import-slot hooking                                                 |
| `Input.*`                 | Pad hook, button state, game-thread tick                            |
| `VideoOut.*`              | Display buffer / flip hooks                                         |
| `Overlay.*`               | Draws the menu straight into the display buffer                     |
| `Menu.*`                  | Immediate-mode menu framework                                       |
| `Features.*`              | Menu pages                                                          |
| `Engine.*`                | Game calls: health, wanted, time, spawning, teleport, velocity, item give, version + online checks |
| `Extras.*`                | Names, weather, money, explosions, pools, delete, doors, engine     |
| `Offsets.h`               | Import slots and core addresses for 01.002.001                      |
| `Vehicles.h`, `ItemNames.h`, `Locations.h` | Model, item and place tables                       |
| `Log.*`, `Notify.*`       | File log, system notifications                                      |
| `Font8x8.h`               | Built-in bitmap font                                                |

## Using this code

You are free to use, change and build on this code. In return:

- **Give credit.** Any project that uses this code, in whole or in part, must credit XeMo and link this repository in its README.
- **Keep it public.** Projects built on this code must stay open source in a public repository. Do not make them private and do not release them closed-source.
- **Do not sell it.** Do not sell this code, or anything built on it, and do not lock it behind a paywall or a key.

## Credits

- Developed by **XeMo**.
- `Font8x8.h`: public-domain 8x8 font by Daniel Hepper, based on Marcel Sondaar's public-domain VGA font.

## Legal

This is an unofficial fan project. It is **not affiliated with, endorsed, sponsored or approved by Rockstar Games, Take-Two Interactive or Sony Interactive Entertainment**. Grand Theft Auto, GTA, PlayStation and PS5 are trademarks of their respective owners and are used here for identification only.

The repository contains no game code, game files, assets or copyrighted material from Rockstar Games, Take-Two Interactive or Sony. It is for use with a copy of the game you own, in offline story mode only. Do not use it online.

The software is provided "as is", without warranty of any kind. Use it at your own risk. The authors are not responsible for any damage, data loss, bans or other consequences that come from using it.
