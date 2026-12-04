# APMI-TTL · 角色 MOD 逐网格半透明前置

[![简体中文](https://img.shields.io/badge/%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-0969da?style=for-the-badge)](./README.md) [![English](https://img.shields.io/badge/English-57606a?style=for-the-badge)](./README.en.md)

[![Stars](https://img.shields.io/github/stars/Farewell-in-a-Dream/APMI-TTL?style=flat&logo=github)](https://github.com/Farewell-in-a-Dream/APMI-TTL/stargazers)
[![Issues](https://img.shields.io/github/issues/Farewell-in-a-Dream/APMI-TTL?style=flat)](https://github.com/Farewell-in-a-Dream/APMI-TTL/issues)
[![Release](https://img.shields.io/github/v/release/Farewell-in-a-Dream/APMI-TTL?sort=date&label=release)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
[![Runtime downloads](https://img.shields.io/github/downloads/Farewell-in-a-Dream/APMI-TTL/latest/APMITTL.zip?label=runtime%20downloads)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)
![Tested loader](https://img.shields.io/badge/APMI-1.2.2.26-3779AC)
[![License](https://img.shields.io/badge/license-mod%20use%20only-7952A8)](LICENSE.txt)

作者 **Farewell in a Dream**

APMI-TTL 让《蓝色星原：旅谣》的角色 MOD 按网格指定不透明度，从 `0`（完全透明）到 `255`（完全不透明）。例如外披填 `100`，袖口填 `192`，金属扣继续按原材质绘制。多个角色可以共用一份前置。

<a id="downloads"></a>

## 下载与安装

**[下载 APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)** · [发行说明](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest) · [中文作者手册](docs/APMITTL-Author-Guide-zh-CN.md)

将压缩包解压到蓝原加载器的 `Mods`，确认入口位于 `Mods/APMITTL/APMITTL.ini`。角色包单独安装。游戏运行中替换文件后，可按一次 **F10** 重载。当前运行库接口为 **2**，已验证加载器为 **APMI 1.2.2.26**。

## 主要功能

| 功能 | 行为 |
|---|---|
| 逐网格不透明度 | 共用同一张贴图的外披与饰边，也可以分别设置不透明度。 |
| 按角色调用 | 角色 MOD 显式提交选中的子网格。单装前置时没有每帧回调。 |
| 按深度混合 | 实体遮挡后方的透明表面，可见层从远到近合成。 |
| 材质兼容 | 保留原材质颜色，底色图和法线图的 Alpha 通道仍可用于原有效果。 |

## 实现方式

角色调用 `CommandList\APMITTL\DrawV2` 后，前置分别捕获网格正面和背面的颜色与深度。角色包通过精确的场景着色器哈希识别合成时机，只在本帧实际提交过几何时通知前置。APMI-TTL 不使用 `ShaderRegex`。具体回调、层数限制和测试方法见作者手册。

## 使用许可

**免费和收费 MOD 均可使用 APMI-TTL；禁止出售 TTL 本体及其修改、改名或重新打包的版本。** 请引导玩家从本项目的发行页免费获取前置。源码公开，限游戏 MOD 用途。在适用法律允许的最大范围内，TTL 按现状提供，作者不承担因使用所产生的责任。[完整许可](LICENSE.txt)
