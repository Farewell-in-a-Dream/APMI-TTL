# APMI-TTL · 角色 MOD 逐网格半透明前置

[![简体中文](https://img.shields.io/badge/%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-0969da?style=for-the-badge)](./README.md) [![English](https://img.shields.io/badge/English-57606a?style=for-the-badge)](./README.en.md)

[![Stars](https://img.shields.io/github/stars/Farewell-in-a-Dream/APMI-TTL?style=flat&logo=github)](https://github.com/Farewell-in-a-Dream/APMI-TTL/stargazers)
[![Issues](https://img.shields.io/github/issues/Farewell-in-a-Dream/APMI-TTL?style=flat)](https://github.com/Farewell-in-a-Dream/APMI-TTL/issues)
[![Release](https://img.shields.io/github/v/release/Farewell-in-a-Dream/APMI-TTL?sort=date&label=release)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
[![Runtime downloads](https://img.shields.io/github/downloads/Farewell-in-a-Dream/APMI-TTL/latest/APMITTL.zip?label=runtime%20downloads)](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip)
![Tested loader](https://img.shields.io/badge/APMI-1.2.2.26-3779AC)
[![License](https://img.shields.io/badge/license-mod%20use%20only-7952A8)](LICENSE.txt)

作者 **Farewell in a Dream**

APMI-TTL 让《蓝色星原：旅谣》的 MOD 作者按网格设置不透明度。例如给外披填 `100`，就是约 39% 不透明，金属扣仍用原材质。用固定值不需要滑块、面板或指定的 Blender 插件。

## 更新内容

- 修复了**半透明披风在人物身前看得见，伸到天空背景上却会缺一截**的问题。
- 新增 **DDS 透明遮罩**。想让蕾丝的孔完全透空，就在黑白 DDS 上把孔画成白色、布面画成黑色。白色部分完全透明，黑色部分保留你给衣物设置的不透明度。

本次更新已通过游戏内实测。

<a id="downloads"></a>

## 怎么用

**玩家：** 把 [APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip) 完整解压到加载器的 `Mods`，同时更新角色 MOD。要看到披风修复，角色包也需要作者适配。游戏开着时按一次 **F10**。

**作者：** 整件披风只想统一半透明，直接填不透明度就行，不需要遮罩或滑块。只有想让某些地方完全透空时，才给那件衣物指定黑白 DDS。 [手写 INI 示例](docs/APMITTL-Author-Guide-zh-CN.md#abi) · [旧角色包怎样适配](docs/APMITTL-Author-Guide-zh-CN.md#callbacks)

## 使用许可

**免费和收费 MOD 均可使用 APMI-TTL；禁止出售 TTL 本体及其修改、改名或重新打包的版本。** 请引导玩家从本项目的发行页免费获取前置。源码公开，限游戏 MOD 用途。在适用法律允许的最大范围内，TTL 按现状提供，作者不承担因使用所产生的责任。[完整许可](LICENSE.txt)
