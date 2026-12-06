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

## What changed

- Fixed a translucent cape looking right in front of the character but disappearing in places against the sky.
- Added **DDS transparency masks**. To cut holes in lace, paint the holes white and the fabric black in a black-and-white DDS. White areas are fully transparent; black areas keep the opacity you set for the garment.

This update has been tested in-game.

<a id="downloads"></a>

## How to use it

**Players:** Extract all of [APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip) into the loader’s `Mods` folder and update the character mod as well. The cape fix needs a character mod that supports it. If the game is running, press **F10** once.

**Authors:** For uniform transparency, just set the garment’s opacity. No mask or slider is needed. Assign a black-and-white DDS to the garment only if you want fully transparent cutouts. [INI examples](docs/APMITTL-Author-Guide-en.md#abi) · [Updating an existing character mod](docs/APMITTL-Author-Guide-en.md#callbacks)

## License

**Free and paid mods may use APMI-TTL. Selling TTL itself or any modified, renamed or repackaged version is prohibited.** Direct players to the project’s Releases page to get the runtime for free. The source is available for game mod use. To the maximum extent permitted by applicable law, TTL is provided as is and the author accepts no liability for its use. [Full license](LICENSE.txt)
