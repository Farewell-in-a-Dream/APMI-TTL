# APMI-TTL · Per-Mesh Transparency Library

[![简体中文](https://img.shields.io/badge/%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-57606a?style=for-the-badge)](./README.md) [![English](https://img.shields.io/badge/English-0969da?style=for-the-badge)](./README.en.md)

[![Stars](https://img.shields.io/github/stars/Farewell-in-a-Dream/APMI-TTL?style=flat&logo=github)](https://github.com/Farewell-in-a-Dream/APMI-TTL/stargazers)
[![Issues](https://img.shields.io/github/issues/Farewell-in-a-Dream/APMI-TTL?style=flat)](https://github.com/Farewell-in-a-Dream/APMI-TTL/issues)
[![Release](https://img.shields.io/github/v/release/Farewell-in-a-Dream/APMI-TTL?sort=date&label=release)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
[![Runtime downloads](https://img.shields.io/github/downloads/Farewell-in-a-Dream/APMI-TTL/latest/APMITTL.zip?label=runtime%20downloads)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)
![Tested loader](https://img.shields.io/badge/APMI-1.2.2.26-3779AC)
[![License](https://img.shields.io/badge/license-mod%20use%20only-7952A8)](LICENSE.txt)

By **Farewell in a Dream**

APMI-TTL lets an *Azur Promilia* mod author set the opacity of each mesh. A cape set to `100` has about 39% opacity; its metal clasp can keep the original material. A fixed value needs no slider, menu, or particular Blender add-on.

## What changed in interface 5?

- **Interface 4 → 5: fixed missing fabric edges against the sky.** A translucent cape could look right over the body but disappear where the sky was drawn over it. The new callbacks composite the fabric after the sky. No texture edits or higher opacity are needed.
- **Coming from interface 2?** Interface 3 added binary masks: white lace holes stay open while black fabric uses the authored opacity. Interface 4 added thin-fabric mode so the two sides of one piece do not blend twice and leave a dark seam. Plain fixed opacity still uses `DrawV2`.

<a id="downloads"></a>

## How to use it

- **Players:** Install the character mod and extract [APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip) into the loader’s `Mods` folder. Look for `Mods/APMITTL/APMITTL.ini`; keep the entire `shaders/` folder next to it. One copy serves all characters. For the sky fix, use an interface 5 runtime **and** a character package updated for the fix. Press **F10** once if the game is running. [Release notes](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
- **Authors:** For ordinary translucent fabric, use `DrawV2` on just that mesh and set `opacity` to the desired value (`0` = invisible, `255` = opaque). Use `DrawV3` if you need a mask, or `DrawV4` for a thin two-sided mesh. Existing fixed values stay the same. To enable the sky fix on an existing mod, update the character’s [scene callbacks](docs/APMITTL-Author-Guide-en.md#callbacks). For a new mod, follow the [complete fixed-opacity INI example](docs/APMITTL-Author-Guide-en.md#abi).

## License

**Free and paid mods may use APMI-TTL. Selling TTL itself or any modified, renamed or repackaged version is prohibited.** Direct players to the project’s Releases page to get the runtime for free. The source is available for game mod use. To the maximum extent permitted by applicable law, TTL is provided as is and the author accepts no liability for its use. [Full license](LICENSE.txt)
