# APMI-TTL · Per-Mesh Transparency Library

[![简体中文](https://img.shields.io/badge/%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-57606a?style=for-the-badge)](./README.md) [![English](https://img.shields.io/badge/English-0969da?style=for-the-badge)](./README.en.md)

[![Stars](https://img.shields.io/github/stars/Farewell-in-a-Dream/APMI-TTL?style=flat&logo=github)](https://github.com/Farewell-in-a-Dream/APMI-TTL/stargazers)
[![Issues](https://img.shields.io/github/issues/Farewell-in-a-Dream/APMI-TTL?style=flat)](https://github.com/Farewell-in-a-Dream/APMI-TTL/issues)
[![Release](https://img.shields.io/github/v/release/Farewell-in-a-Dream/APMI-TTL?sort=date&label=release)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
[![Runtime downloads](https://img.shields.io/github/downloads/Farewell-in-a-Dream/APMI-TTL/latest/APMITTL.zip?label=runtime%20downloads)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)
![Tested loader](https://img.shields.io/badge/APMI-1.2.2.26-3779AC)
[![License](https://img.shields.io/badge/license-mod%20use%20only-7952A8)](LICENSE.txt)

By **Farewell in a Dream**

APMI-TTL lets an *Azur Promilia* character mod set opacity per mesh, from `0` (fully transparent) to `255` (fully opaque). A cape can use `100`, its cuffs `192`, and its clasp can keep its original material. Multiple character mods share one runtime installation.

<a id="downloads"></a>

## Download and install

**[Download APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)** · [Release notes](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest) · [English author’s guide](docs/APMITTL-Author-Guide-en.md)

Extract the archive into the loader’s `Mods` directory. The entry point should be `Mods/APMITTL/APMITTL.ini`. Install character mods separately. If the game is running, press **F10** once after replacing the files. Runtime interface **2** has been verified with **APMI 1.2.2.26**.

## Features

| Feature | Behavior |
|---|---|
| Per-mesh opacity | A cape and its trim can use different opacity values even when they share a texture. |
| Opt-in draws | The character mod explicitly submits each selected submesh. Installing the runtime alone adds no per-frame callbacks. |
| Depth-aware blending | Opaque geometry occludes transparent surfaces behind it. Visible layers blend from far to near. |
| Material compatibility | The original material supplies the color. Diffuse and normal-map alpha remain available for their existing effects. |

## How it works

A character calls `CommandList\APMITTL\DrawV2` to submit a submesh. The runtime captures front and back surface color and depth. The character mod matches an exact scene shader hash to time the composite and sends notifications only in frames in which it submitted geometry. APMI-TTL does not use `ShaderRegex`. The author’s guide covers callbacks, layer limits and testing.

## License

**Free and paid mods may use APMI-TTL. Selling TTL itself or any modified, renamed or repackaged version is prohibited.** Direct players to the project’s Releases page to get the runtime for free. The source is available for game mod use. To the maximum extent permitted by applicable law, TTL is provided as is and the author accepts no liability for its use. [Full license](LICENSE.txt)
