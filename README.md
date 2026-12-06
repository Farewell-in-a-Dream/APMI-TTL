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

## 接口 5 相比上一版改了什么？

- **接口 4 → 5：修复天空盖住衣边。** 半透明衣物在身体前能看见、伸到天空背景上却缺一截，是天空后画造成的。接口 5 让这件衣物在对应天空画完后再合成，不用改贴图或调高不透明度。
- **如果从接口 2 升级**：接口 3 新增二值遮罩，蕾丝的白孔保持透明，黑色布面用作者设定的值；接口 4 新增薄布模式，避免同一片布正反面叠画出深色硬线。普通固定不透明度沿用原来的 `DrawV2`。

<a id="downloads"></a>

## 怎么用

- **玩家：** 安装角色 MOD，把 [APMITTL.zip](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest/download/APMITTL.zip) 解压到加载器的 `Mods`，确认有 `Mods/APMITTL/APMITTL.ini` 和同目录的完整 `shaders/`。多个角色只装一份。要修复天空前缺边，**前置选接口 5，角色包也要换成作者已适配的版本**。游戏开着时按一次 **F10**。[发行说明](https://github.com/Farewell-in-a-Dream/APMI-TTL/releases/latest)
- **作者：** 普通半透明只需让目标网格用 `DrawV2`，把 `opacity` 设为所需数值（`0` 隐藏，`255` 不透明）。有镂空遮罩才选 `DrawV3`，双面薄布选 `DrawV4`。旧包已有的固定值不用改；要修复天空缺边，更新角色的[场景回调](docs/APMITTL-Author-Guide-zh-CN.md#callbacks)。第一次接入可直接看[固定值的完整 INI 示例](docs/APMITTL-Author-Guide-zh-CN.md#abi)。

## 使用许可

**免费和收费 MOD 均可使用 APMI-TTL；禁止出售 TTL 本体及其修改、改名或重新打包的版本。** 请引导玩家从本项目的发行页免费获取前置。源码公开，限游戏 MOD 用途。在适用法律允许的最大范围内，TTL 按现状提供，作者不承担因使用所产生的责任。[完整许可](LICENSE.txt)
