# APMI-TTL – Per-Mesh Transparency Library

[![Stars](https://img.shields.io/github/stars/Farewell-in-a-Dream/APMI-TTL?style=flat&logo=github)](https://github.com/Farewell-in-a-Dream/APMI-TTL/stargazers)
[![Issues](https://img.shields.io/github/issues/Farewell-in-a-Dream/APMI-TTL?style=flat)](https://github.com/Farewell-in-a-Dream/APMI-TTL/issues)
[![Release](https://img.shields.io/github/v/release/Farewell-in-a-Dream/APMI-TTL?sort=date&label=release)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
[![Runtime downloads](https://img.shields.io/github/downloads/Farewell-in-a-Dream/APMI-TTL/latest/APMITTL.zip?label=runtime%20downloads)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)
![Tested loader](https://img.shields.io/badge/APMI-1.2.2.26-3779AC)
[![License](https://img.shields.io/badge/license-mod%20use%20only-7952A8)](LICENSE.txt)

By **Farewell in a Dream**.

Set opacity from **0** (fully transparent) to **255** (fully opaque) for individual character meshes in *Azur Promilia*. Mods supply an integer when they draw the part. The original material provides the color, so authors can preserve the diffuse and normal-map channels.

**APMITTL 接口 2** 让《蓝色星原：旅谣》角色 MOD 按网格设置不透明度。只安装前置时没有全局绘制回调。兼容性已在 APMI 1.2.2.26 下验证。

<a id="downloads"></a>

## Downloads / 下载

Download **[APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)** from [Releases](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases). Extract it under the game loader’s `Mods` directory. The installed entry point should be `Mods/APMITTL/APMITTL.ini`. Multiple character mods can share one installation.

在本仓库的 Releases 页面下载 **APMITTL.zip** 并解压到蓝原加载器的 `Mods`。角色 MOD 单独安装。更新文件后，正在运行的游戏可按一次 **F10** 重载。

[中文作者手册](docs/APMITTL-Author-Guide-zh-CN.md) · [English author’s guide](docs/APMITTL-Author-Guide-en.md)

## How it works / 实现方式

| 特色 / Feature | 行为 / Behavior |
|---|---|
| 逐网格不透明度 · Per-mesh opacity | 披纱可填 `100`、袖口填 `192`，金属扣沿用原材质。A cape and its trim can share textures while using different opacities. |
| 角色主动调用 · Opt-in draws | 角色提交选中的子网格后才参与合成。Installing the runtime by itself adds no per-frame callbacks. |
| 深度遮挡 · Depth-aware blending | 透明层按深度从远到近混合。Opaque scene geometry occludes surfaces behind it. |
| 材质兼容 · Material compatibility | 保留原材质颜色，不占用底色或法线图的 Alpha 通道。The runtime uses no `ShaderRegex` rewrite. |

A character mod calls `CommandList\APMITTL\DrawV2` for its selected submesh. The runtime captures front and back surfaces, tests them against scene depth, and composites visible layers from far to near. The character mod registers an exact scene shader hash for timing and issues notifications only when it submitted geometry that frame. The runtime uses no `ShaderRegex`. The guides cover the required callbacks, layer limits and testing.

## License / 使用许可

**免费和收费 MOD 均可使用 APMITTL。TTL 本体及其改名、修改或重新打包的版本禁止售卖。** 请将玩家引导到官方发布页免费下载前置。本项目公开源码，使用范围限于游戏 MOD。在适用法律允许的最大范围内，TTL 按现状提供，作者不承担使用所产生的责任。

**Free and paid mods may use APMITTL. Selling TTL itself, including renamed, modified or repackaged versions, is prohibited.** Players can download the runtime free of charge from the official release page. The source is available under a mod-use-only license with a disclaimer of warranty and liability.

[完整中英文使用许可 / Full license](LICENSE.txt)
