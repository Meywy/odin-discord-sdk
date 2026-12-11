# odin-discord-sdk

Odin bindings for **Discord Rich Presence**, built on Discord's Social SDK C API.

No OAuth and no account linking. If the desktop Discord client is running and your
Application ID is valid, your game shows up as *Playing …* on the user's profile.

## Status

- **Scope:** Rich Presence only — set, clear, and pump updates.
- **Targets:** the Discord Social SDK C API (`cdiscord.h`). Struct layouts and enum
  values match that header; if your SDK version differs, re-check them (see
  [Verifying the bindings](#verifying-the-bindings)).
- **Tested with:** Odin `dev-2026-12`.

## Requirements

- [Odin](https://odin-lang.org/) (the current dev build).
- The Discord Social SDK shared library for your platform (not included — see below).
- The Discord desktop client running for presence to appear.

## Install

Clone into your project:

```sh
git clone https://github.com/Meywy/odin-discord-sdk libs/odin-discord-sdk
```

Then import it directly:

```odin
import discord "libs/odin-discord-sdk/src"
```

Or expose it through a collection:

```sh
odin build . -collection:ext=libs
```

```odin
import discord "ext:odin-discord-sdk/src"
```

## Supply the Discord SDK binary

This repo does **not** ship Discord's SDK, and you may not redistribute it. Get your
own copy and drop the shared library into the matching folder:

| Platform | Library to place in repo | Loaded at runtime |
| --- | --- | --- |
| Windows | `lib/windows/discord_partner_sdk.lib` | `discord_partner_sdk.dll` |
| Linux | `lib/linux/libdiscord_partner_sdk.so` | same `.so` |
| macOS | `lib/macos/libdiscord_partner_sdk.dylib` | same `.dylib` |

Steps:

1. In the [Developer Portal](https://discord.com/developers/applications), create an
   app and enable the Social SDK.
2. Download the C++ Social SDK for your platform.
3. Copy the library into the matching `lib/` folder shown above.
4. At runtime, make sure the `.dll` / `.so` / `.dylib` can be loaded (for example,
   place it next to your executable, or add it to `LD_LIBRARY_PATH` /
   `DYLD_LIBRARY_PATH` on Linux/macOS — the Nix dev shell does this automatically).

The SDK binaries are git-ignored, so you won't accidentally commit them. On Linux,
`libdiscord_partner_sdk.so` also links against ALSA (`libasound.so.2`), PulseAudio
(`libpulse.so.0`), X11 (`libX11.so.6`), and `libatomic.so.1` (all provided by
`flake.nix`).

## Quick start

```odin
package main

import "core:time"
import discord "libs/odin-discord-sdk/src"

APPLICATION_ID :: 123456789012345678 // replace with your own from the Developer Portal

main :: proc() {
	if err := discord.init(APPLICATION_ID); err != .None {
		return
	}
	defer discord.shutdown()

	discord.set_presence("In the main menu", "Looking for a match")

	for {
		discord.update() // pump the SDK once per frame
		time.sleep(16 * time.Millisecond)
	}
}
```

The first line (`details`) is rendered above the second line (`state`), as Discord
lays them out.

## API

| Proc | Purpose |
| --- | --- |
| `init(application_id: u64) -> Error` | Create the client and set your Application ID. |
| `set_presence(details, state: string, type: Activity_Types = .Playing) -> Error` | Update Rich Presence. |
| `clear_presence() -> Error` | Remove Rich Presence. |
| `update()` | Pump the SDK; call every frame. |
| `shutdown()` | Release the client (safe to call more than once). |

- `Error` is `enum { None, Not_Initialized, Already_Initialized }`.
- `Activity_Types` is `enum c.int { Playing, Streaming, Listening, Watching, Custom, Competing, Hang }`.

The raw `Discord_*` procs (`RunCallbacks`, `Client_*`, `Activity_*`,
`ClientResult_*`) and string helpers (`string_view`, `activity_set_details`,
`activity_set_state`) are also exported for advanced use.

## Notes

- **No OAuth:** Rich Presence works as soon as the client is created and the
  Application ID is set. You do not need to `Connect()` or authorize a user.
- **Pump callbacks:** `update()` drives `Discord_RunCallbacks`. Presence updates are
  asynchronous and only progress while you pump, so call it regularly (once per frame
  or tick).
- **Single-threaded:** the SDK delivers callbacks on the thread that calls
  `update()`. Keep all `discord.*` calls on one thread.
- **Strings are borrowed:** helpers like `set_presence` pass views into your strings;
  the SDK copies them during the call, so the originals only need to live for that
  call.

## Development (Nix)

```sh
nix develop
odin run examples/presence
```

The Nix shell provides `odin`, `ols`, and the Linux runtime libraries needed by
`libdiscord_partner_sdk.so`, and configures `LIBRARY_PATH` and `LD_LIBRARY_PATH`
to pick up `lib/linux`.

The `examples/presence` directory contains a small runnable program using the
high-level API (replace `APPLICATION_ID` in `examples/presence/main.odin` with
your own).

## Verifying the bindings

The bindings in `src/discord.odin` and `src/types.odin` mirror the Social SDK C header
(`cdiscord.h`) — including the `{ptr, size}` `String` layout, single-pointer
opaque handles (`Client`, `Activity`, `Client_Result`), and `Activity_Types`
enum values. If you update to a newer SDK version and something changes in
`cdiscord.h`, update `src/discord.odin` and `src/types.odin` only; the rest of the
library is built on top.

## License

This code is MIT (see [LICENSE](LICENSE)). Discord's SDK is not included and is
governed by its own terms.
