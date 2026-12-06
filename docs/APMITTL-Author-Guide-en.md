# APMITTL Mod Author’s Guide

[Chinese edition](APMITTL-Author-Guide-zh-CN.md) · [Download the standalone TTL runtime](../README.md#downloads)

<a id="ttl-interface-5"></a>

## What changed?

- **Interface 4 → 5: fixed missing fabric edges against the sky.** A translucent cape could look right over the body but disappear where the sky was drawn over it. The new callbacks composite the fabric after the sky. No texture edits or higher opacity are needed.
- **Coming from interface 2?** Interface 3 added binary masks: white lace holes stay open while black fabric uses the authored opacity. Interface 4 added thin-fabric mode so the two sides of one piece do not blend twice and leave a dark seam. Plain fixed opacity still uses `DrawV2`.

## How to use it

1. **Install.** Extract the runtime into the game's `Mods` folder. Keep `APMITTL/APMITTL.ini` and `APMITTL/shaders/` together. Install the character mod separately. For the sky fix, check that `APMITTL.ini` declares `global locked $version = 5` and use a character mod updated for interface 5. Press **F10** if the game is running.
2. **Set a fixed value.** For example, on the cape's draw use `DrawV2` with `opacity = 100` (about 39% opaque). Leave the clasp's draw alone. Keep the original mesh indices and outfit conditions. No slider, menu, or specific authoring tool is required. [Complete INI example](#abi)
3. **Upgrade an existing mod.** Keep its draw calls and opacity values. For offscreen transparency, add the **pre-lighting and post-sky callbacks** from the [callback example](#callbacks), keeping the existing post-lighting and end-of-frame notifications. Updating the runtime alone does not add these calls to an old character mod.

---

**INI reference:** [Geometry and fixed-opacity example](#abi) · [Scene callbacks](#callbacks) · [Troubleshooting](#troubleshooting). The sections below are for authors wiring up or debugging a character mod.

<a id="quickstart"></a>

## 1. Start with a single cape

### 1.1 Install the runtime and check the layout

Extract one copy of APMITTL into the `Mods` directory used by the Azur Promilia loader, keeping the paths inside the archive intact. Place the character mod alongside it. `ExampleCape` is a sample name. Use your character mod’s actual layout for meshes and textures.

```text
Mods/
├─ APMITTL/
│  ├─ APMITTL.ini
│  └─ shaders/
│     ├─ composite.hlsl
│     ├─ forward_composite.hlsl
│     ├─ masked_opacity.hlsl
│     ├─ opacity.hlsl
│     ├─ thin_composite.hlsl
│     ├─ thin_encoding.hlsli
│     └─ thin_resolve.hlsl
└─ ExampleCape/
   ├─ mod.ini
   ├─ Meshes/
   ├─ Textures/
   └─ res_ini/
      └─ apmi_ttl_scene.ini
```

The runtime entry point should be `Mods/APMITTL/APMITTL.ini`. The last file, `apmi_ttl_scene.ini`, belongs to the character mod. Create it only if the mod needs a separate scene hook. Check the lighting PS and sky VS separately: append to each existing override and add only missing overrides to the helper (§5.5). Installing the runtime alone leaves every character’s appearance unchanged.

### 1.2 Connect the first part

1. **Establish a baseline.** Back up the character INI and confirm that both the cape and the body render correctly. Pick a camera angle where part of the cape overlaps the body and the rest overlaps a textured background.
2. **Identify the draw.** Find the character, outfit and submesh conditions that draw the cape. Record all arguments to the original `drawindexed` or `drawindexedinstanced`. In a test copy, temporarily skip that subdraw. Only the cape should disappear. Restore the command before adding translucency.
3. **Connect the main color pass and its verified auxiliary passes.** In the main-camera color branch, replace the original subdraw with `DrawV2` and start with opacity `100`. Route any confirmed main-camera depth or outline pass for the same mesh through phase 2. Sections 5 and 6 cover the arguments and how to identify each pass.
4. **Let the character deliver notifications.** Declare the submission flag, scene callback and end-of-frame cleanup in the character’s own namespace. One set serves all of this character’s offscreen draws (phases 1/2). See [sections 5.4 and 5.5](#callbacks).
5. **Load the files and inspect the result.** After saving the files, press **F10** once if the game is running, or launch the game normally. After the character has rendered for several consecutive frames, check that background details show through the cape. Then inspect the clasp and any garments you left alone. Section 7 explains the warmup after a configuration reload. An ordinary visual check requires no frame capture.

**Compare three values on your first test.** Use the same outfit and camera for `0`, `100` and `255`. Zero identifies the target mesh, `100` tests fractional blending, and `255` gives a fully opaque reference. If hiding and restoring both work but `100` still looks opaque, check the main color branch and the scene callback first.

<a id="opacity"></a>

## 2. Choosing opacity and preserving material effects

### 2.1 Opacity reference

Enter a **whole number from 0 to 255**. For one visible layer, the surface’s blend weight is `opacity ÷ 255` and the background weight is `1 − surface weight`. To let about 60% of the background through, use approximately `255 × (1 − 0.60) = 102`. Entering `0.4` in the integer field does not give 40% opacity.

| Value | Surface weight | Background weight | What to look for |
|---:|---:|---:|---|
| 0 | 0% | 100% | The target submesh disappears. Use this to check the selection. |
| 64 | 25.1% | 74.9% | Background detail is clear and the surface color is faint. |
| 100 | 39.2% | 60.8% | The edges of the body or scenery show through a single layer of fabric. |
| 128 | 50.2% | 49.8% | A single surface and its background contribute about equally. |
| 192 | 75.3% | 24.7% | The garment’s color dominates, with a little background visible. |
| 255 | 100% | 0% | The layer is fully opaque wherever geometry covers the pixel and the fragment survives clipping. |

These percentages describe the color blend during rendering. Base color, lighting and post-processing still affect the screenshot. If a line of sight passes through two independently blended surfaces at `128`, the original background contributes approximately `(1 − 128/255)² ≈ 24.8%`. This calculation does not count the two windings of one resolved thin-fabric submission as independent layers. Nearly coincident duplicate meshes can produce a similar effect.

### 2.2 Fixed opacity or per-pixel transparency?

| Artistic goal | How to achieve it |
|---|---|
| Let the background show through an entire piece of fabric while retaining its color and weave | Set a fixed opacity for the submesh and keep its original base-color, normal and lighting textures bound. |
| Give a sheer panel solid trim and an opaque metal clasp | Split the parts that need independent control into separate draws. Replace only the draws whose opacity should change. |
| Preserve a texture’s opaque embroidery, open holes and smooth transitions | Keep that part’s native per-pixel transparent material. A fixed value assigns one weight to the entire draw. |
| Darken the skin tone or pattern already visible through gauze | Examine the base-color RGB first. Pink tones, weave and skin shadows may already be painted into the texture. Actual blending also reveals moving objects behind the fabric. |
| Keep a naturally translucent accessory looking as it does now | Leave its original draw in place. Forcing `255` changes the appearance of an originally transparent part. |

In the native assets examined, an opaque garment and a translucent garment can share a normal map. Some `Standard_Transparent` variants use `(1 − N.A) × vertex-color alpha` with normal mapping enabled and the wetness branch off. An opaque `Standard` pass examined for comparison writes an output alpha of 1. **The caller supplies APMITTL’s opacity**, so an opaque garment can retain all of its original D, N and lighting-map channels.

<a id="objects"></a>

## 3. Multiple parts, outfit switches and levels of detail

**Independent opacity requires an independently submitted draw range.** Two garments can use different opacity values even when they share a texture, an index buffer (IB), or the same original character draw. What matters is the index range you submit to APMITTL and whether the current outfit should draw that range.

Suppose three parts occupy consecutive ranges in the current IB. The values below illustrate the layout. Take your own values from the exported mesh.

| Part | Original draw | Change |
|---|---|---|
| Metal clasp | `drawindexed = 900, 0, 0` | Keep the original draw and material. |
| Cape | `drawindexed = 360, 900, 0` | Use `100` in the cape branch, an index count of `360`, and a first index of `900`. |
| Cuff | `drawindexed = 240, 1260, 0` | Use `192` in the cuff branch, an index count of `240`, and a first index of `1260`. |

- **Two opacity values within one mesh.** Split the sheer panel and trim into two submeshes or two non-overlapping index ranges. Preserve their UVs, weights, morphs and binding order. Adding a material slot has no effect on TTL’s granularity if the entire mesh is still submitted in one draw.
- **One garment appears in several outfits.** Keep each TTL call inside the outfit condition that originally controlled that draw. Switching away should stop the submission. Showing or hiding the character’s control panel is independent of the garment’s visibility.
- **The same IB contains unaffected parts.** Keep the original material binding order and leave each unselected part’s draw in place. Replace the target subdraw. Wrapping the entire IB entry point can also capture its neighbors. Changing opacity does not require rebinding all textures for every subsequent mesh.
- **Several instances of the same character are visible.** Preserve `INSTANCE_COUNT`, `FIRST_INSTANCE` and any expressions the original branch derives from them. If the original mod draws one instance per call, continue to pass that call’s own count and starting instance.
- **Different LODs in the character screen, party setup or open world.** Verify the IB, index range, input layout, pose source and pass in each context. A component number from a character screen or a draw number in a frame capture only identifies an entry within its original context.

<a id="release"></a>

## 4. Packaging, installation, upgrades and removal

**Each mod owns its character data. The runtime is shared.** Ship the mesh, textures, outfit switches, and, for offscreen submissions, the role-local `$apmi_ttl_called` flag and callbacks with the character. Players install one copy of APMITTL. The runtime does not add a hotkey, menu or mesh selector to a character on its own.

| What the character mod does | What the player installs |
|---|---|
| Calls `CommandList\APMITTL\DrawV2` for intermediate opacity on normally opaque clothing | The draw entry point requires at least interface 2; the post-sky timing below requires 5. |
| Uses `DrawV3` for masks or `DrawV4` for thin fabric | The draw calls require interface 3 and 4 respectively. |
| Registers the pre-lighting and post-sky callbacks | Requires interface 5 for sky silhouettes. List the highest interface required by the character package. |
| Hides a part by omitting its draw, or keeps an opaque part’s original draw | The character mod alone is sufficient if it contains no other TTL calls. |
| Sets fixed blending locally in a confirmed native forward transparency pass | Local fixed blending needs no TTL; other calls determine the package dependency. See section 6.2. |

**Check the files you will distribute.** Search all final character INIs for `DrawV2`, `DrawV3`, `DrawV4` and the sky callbacks and check that the listed dependencies agree. Include the character’s separate scene callback file when used. List any additional panel or physics dependencies separately. Test installation into a clean character directory so old INIs, caches or test files cannot mask a missing file.

**Sample release note**

> The cape in this character mod uses APMITTL interface 5 at opacity 100. Place the complete character folder and a runtime supporting interface 5 under the Azur Promilia loader’s Mods directory. If interface 5 is already installed, update only the character mod. After replacing all files while the game is running, press F10 once to reload.

**Upgrading from interface 1.** Players need the updated runtime and a character mod that uses interface 2. The legacy `CommandList\APMITTL\Draw` entry point retains a fallback in interface 2. With valid draw arguments and an opacity above zero, it issues the original draw. Restore offscreen translucency by migrating the geometry submission, scene callback and end-of-frame cleanup together. Renaming the draw command alone leaves out both callbacks.

**Removing TTL from one character.** Restore each selected mesh’s original draw, outfit and instance conditions. Once no phase 1/2 calls remain, remove that character’s TTL scene and frame-end hooks and submission flag. Preserve other commands in shared overrides; remove the helper file only if nothing else uses it. Phase 3 `DrawV3`/`DrawV4` still requires TTL until those draws are restored too. Keep the runtime installed for other characters that need it.

<a id="abi"></a>

## 5. Connecting an existing character mod to TTL by hand

These steps apply to **APMI character packages that already draw custom meshes correctly**. Find the original target mesh draw and its character identity, outfit conditions, geometry and material bindings. These conditions and bindings remain in effect when connecting TTL. The examples use the namespace `ExampleCape`. Keep your mod’s existing namespace and substitute its name in qualified references. The draw examples assume a compatible runtime is installed and do not automatically handle a missing or outdated runtime. To support those cases, add a dependency check or version guard with the original draw as fallback, and test both cases. `DrawV3` and `DrawV4` require interfaces 3 and 4 respectively; post-sky compositing requires interface 5.

### 5.1 Public entry points

| Entry point | When called and by whom | Purpose |
|---|---|---|
| `CommandList\APMITTL\DrawV2` | Called by the character package in the identified draw branch for the target submesh | Uses the supplied parameters to capture color, suppress an auxiliary draw or issue the original draw, according to the phase. |
| `CommandList\APMITTL\DrawV3` | Called for a masked submesh or dynamic forward opacity | Applies the selected mask channel and opacity to this draw. |
| `CommandList\APMITTL\DrawV4` | Called for thin fabric | Blends the nearest covered surface once per pixel for that mesh. |
| `CommandList\APMITTL\Scene` | After the character has submitted this frame, notify before lighting, after lighting, and after sky | Phase 4 records the view, the post-lighting call retains compatibility, and phase 5 composites to the matching targets. |
| `CommandList\APMITTL\FrameEnd` | Called by the character package in **Present post** after checking its character flag | Ends the current submission frame and clears unconsumed layers. The character then clears its own call flag. |

`$\APMITTL\version` is `5`. Interface fields are in the public namespace. `$apmi_ttl_called`, object switches and mesh ranges belong to the character's namespace. The runtime manages internal intermediate variables, layer counts, front and back surface resources and temporary shader parameters. Authors only need the entry points and fields listed here.

### 5.2 Parameters for each draw

| INI field | Meaning and how to fill it in |
|---|---|
| `$\APMITTL\opacity` | Opacity for this draw, an integer from `0–255`, for example `100`. Reset to the default `255` after each call. |
| `$\APMITTL\phase` | `1` for a confirmed main-view color draw, `2` for its confirmed auxiliary draw, `3` only for a confirmed native forward color draw with `DrawV3`/`DrawV4`, and `0` for the original draw. See section 6. |
| `$\APMITTL\mask_channel`, `Resource\APMITTL\Mask` | For `DrawV3`/`DrawV4`, channels R/G/B/A are `0/1/2/3`; `-1` disables the mask. The resource refers to the current 2D mask. The call resets the channel and clears the reference. |
| `$\APMITTL\index_count` | Submesh index count. In a triangle list, 120 triangles correspond to 360 indices. Enter the index count. |
| `$\APMITTL\instance_count` | Instance count for this draw. Use `1` for an original `drawindexed`. For an instanced subdraw retain its actual value or expression. |
| `$\APMITTL\first_index` | Start index of the target submesh in the **currently bound IB**, measured in indices. After switching to the author's merged IB, use the submesh offset in that IB. |
| `$\APMITTL\base_vertex` | Base vertex offset. Retain the third `drawindexed` parameter or fourth `drawindexedinstanced` parameter of the original subdraw. Use zero only if the original is zero. |
| `$\APMITTL\first_instance` | Starting instance. Use `0` for a non-instanced draw. For an instanced draw retain the fifth parameter of the original subdraw, including its per-instance offset expression. |

For `drawindexed = 360, 900, 0`, the five geometry parameters map to **`360, 1, 900, 0, 0`**. For `drawindexedinstanced = 360, INSTANCE_COUNT, 900, 4, FIRST_INSTANCE`, they are **`360, INSTANCE_COUNT, 900, 4, FIRST_INSTANCE`**. If the original package splits an instance window into multiple draws, continue passing each draw's own instance count and first instance. Applying the entire native API call's `INDEX_COUNT` and `FIRST_INDEX` to every split piece can draw adjacent meshes into the transparent layer.

**Optional: lace mask with fixed opacity.** Keep the geometry arguments and phase from the draw example below. Set `opacity = 100` in the APMITTL namespace and bind your mask just before calling `DrawV3` instead of `DrawV2`; for offscreen phases 1/2 retain the character submission flag. This example reads R: samples below 0.5 use the fixed value, and samples at or above 0.5 leave a hole.

```ini
Resource\APMITTL\Mask = ref ResourceExampleLaceMask
$\APMITTL\mask_channel = 0
run = CommandList\APMITTL\DrawV3
```

### 5.3 Replace one line in the target color draw

The following is a **fragment inside the color branch**. Assume character identity, outfit and main-view color pass have already been confirmed. This branch has just bound the cape's IB, VB and material, and originally executes `drawindexed = 360, 900, 0` here. Replace that line with the entire block. `360` and `900` demonstrate parameter mapping only. Use your own index range when adapting it.

```ini
$\APMITTL\opacity = 100
$\APMITTL\phase = 1
$\APMITTL\index_count = 360
$\APMITTL\instance_count = 1
$\APMITTL\first_index = 900
$\APMITTL\base_vertex = 0
$\APMITTL\first_instance = 0
$apmi_ttl_called = 1
run = CommandList\APMITTL\DrawV2
```

This `DrawV2` has already handled the draw. Keeping the original `drawindexed` later in the same branch draws an extra opaque cape. Unselected clasps still execute their own `drawindexed` at their original location. If another selected garment shares the IB, write all fields again in its own branch, including its own `opacity` and `first_index`. The runtime resets input parameters after each call.

**Auxiliary branch for this fixed-opacity `DrawV2` example.** In a confirmed main-view auxiliary pass, fill in the same seven fields according to its original subdraw, set `phase` to `2`, set the character flag first and call `DrawV2`. During normal continuous compositing this lets the corresponding auxiliary draw make way for geometry behind it. If the scene is not ready, it can still fall back to the original draw. Keep original commands for unknown passes. Ordinary shadows and reflections continue on their respective original paths.

**Handling endpoints.** For `0`, you can omit the selected mesh's draw directly, covering its actual color, depth and auxiliary branches. For `255` on an ordinary opaque material without a mask or thin-fabric treatment, retain the original draw. A masked draw at `255` still needs submission to preserve white holes; a thin draw still needs submission if the single-surface effect is required. To force `255` on a natively transparent material, see 6.2.

<a id="callbacks"></a>

### 5.4 Register the character’s scene and frame-end callbacks

Merge the following into the **character's own `mod.ini`**. If `[Constants]` or `[Present]` already exists, merge only the relevant lines into the existing sections and preserve the existing order of other features. Retain an existing `namespace` value.

```ini
namespace = ExampleCape

[Constants]
global $apmi_ttl_called = 0

[CommandListAPMITTLSceneBegin]
if $apmi_ttl_called && $\APMITTL\version >= 5
    local $saved_phase = $\APMITTL\phase
    $\APMITTL\phase = 4
    run = CommandList\APMITTL\Scene
    $\APMITTL\phase = $saved_phase
endif

[CommandListAPMITTLAfterSky]
if $apmi_ttl_called && $\APMITTL\version >= 5
    local $saved_phase = $\APMITTL\phase
    $\APMITTL\phase = 5
    run = CommandList\APMITTL\Scene
    $\APMITTL\phase = $saved_phase
endif

[CommandListAPMITTLScene]
if $apmi_ttl_called
    run = CommandList\APMITTL\Scene
endif

[CommandListAPMITTLFrameEnd]
if $apmi_ttl_called
    run = CommandList\APMITTL\FrameEnd
    $apmi_ttl_called = 0
endif

[Present]
post run = CommandListAPMITTLFrameEnd
```

The `if/endif` is in the character-private command sections. `post run` selects execution timing. `$apmi_ttl_called` is an ordinary `global`, initialized to `0`. Only a branch submitting phase 1 or 2 sets it to `1`. The end-of-frame wrapper clears it. Making it `persist`, keeping it enabled through a panel switch, or setting it to `1` merely because the character is in the party loses the condition that geometry was actually submitted this frame.

### 5.5 Choose where to register the scene callback

For an existing lighting PS override (`7f6fedbf7d413ef4`), append both lines below and preserve the existing markers and commands. Append `post run = CommandListAPMITTLAfterSky` to the sky VS override (`7fb275614c5f9d2b`).

```ini
pre run = CommandListAPMITTLSceneBegin
post run = CommandListAPMITTLScene
```

Add any missing override to `res_ini/apmi_ttl_scene.ini`. This example registers both lighting and sky for `ExampleCape`.

```ini
namespace =

[ShaderOverride!APMITTLScene_e2ba9a386a8fd9f6]
hash = 7f6fedbf7d413ef4
allow_duplicate_hash = overrule
pre run = CommandList\ExampleCape\APMITTLSceneBegin
post run = CommandList\ExampleCape\APMITTLScene

[ShaderOverride!APMITTLSky_e2ba9a386a8fd9f6]
hash = 7fb275614c5f9d2b
allow_duplicate_hash = overrule
post run = CommandList\ExampleCape\APMITTLAfterSky
```

Use a distinct section name for each character. One reusable naming method is to hash the **UTF-8 bytes of the character namespace exactly as written** with SHA-256 and use the first 16 characters of the lowercase hexadecimal string as the suffix. `ExampleCape` yields `e2ba9a386a8fd9f6`. Renaming only the character folder leaves these hooks unchanged if `namespace` stays the same. If you change `namespace` in the character INI, recompute the suffix for both `ShaderOverride!APMITTLScene_…` and `ShaderOverride!APMITTLSky_…`, and update all three `CommandList\ExampleCape\…` calls to the new namespace. Keep the helper’s `namespace =` empty and both shader hashes unchanged. APMI 1.2.2.26 merges command lists with the same shader hash, and a section parsed later may affect `filter_index`. The separate file above uses an early-sorting section name, while the original character section retains its own index. Test all characters together before release.

`7f6fedbf7d413ef4` identifies the verified stage at which the scene can be composited. Keep the cape’s geometry submission inside its character branch. Moving `DrawV2` geometry submission into this scene callback in a handwritten package draws with the wrong buffer, camera or material state.

### 5.6 Put the parts back into the same submesh branch

Below is a **complete draw branch with fallback**, replacing the single-phase example in 5.3. It handles only the example subdraw `360, 900, 0`. The existing character mod has already checked character identity and outfit visibility in the outer scope and bound the cape material and buffers. The character-private `$cape_route` uses `0` for other paths, `1` for this character's confirmed color VS callback, and `2` for its confirmed paired outline VS callback. The author defines `1` and `2` in their own character package.

Add `global $cape_route = 0` to the character's existing `[Constants]`. In the **existing** color VS callback, set `pre $cape_route = 1` immediately before its original synchronous draw command and `pre $cape_route = 0` after it. In the paired outline VS callback, similarly set it to `2` and then clear it. Preserve the original IB, character and instance conditions. The target subdraw must execute before that callback returns for the marker to identify it. Characters with another stage-identification method can reuse their own reliable criteria.

The example's `26, 29, 24, 28, 34` and depth format `20` come from a verified five-target layout. Use these checks only if your own main-view capture confirms the same formats and distinguishes them from other cameras and passes. A pure depth auxiliary pass has a different output layout and must be handled separately using its own evidence.

```ini
if ($cape_route == 1 || $cape_route == 2) && ps !== null && oD !== null && o0 !== null && o1 !== null && o2 !== null && o3 !== null && o4 !== null && o5 === null && o6 === null && o7 === null && o0->format == 26 && o1->format == 29 && o2->format == 24 && o3->format == 28 && o4->format == 34 && oD->format == 20
    $\APMITTL\opacity = 100
    $\APMITTL\phase = $cape_route
    $\APMITTL\index_count = 360
    $\APMITTL\instance_count = 1
    $\APMITTL\first_index = 900
    $\APMITTL\base_vertex = 0
    $\APMITTL\first_instance = 0
    $apmi_ttl_called = 1
    run = CommandList\APMITTL\DrawV2
else
    drawindexed = 360, 900, 0
endif
```

The `else` is the original draw **when this selected submesh encounters another pass**. If the existing MOD takes over a native call, retain its existing outer `handling = skip` and replacement drawing flow. Adding `handling = skip` unconditionally to a shared VS broadens the takeover and can make other characters using the same shader disappear. In test output, you can change just one cape value, then compare the clasps' conditions, texture slots, index ranges and draw counts line by line.

<a id="passes"></a>

## 6. Distinguishing color, auxiliary and native transparent draws

### 6.1 Converting ordinary opaque clothing to offscreen transparency

A mesh is usually drawn multiple times per frame. The main color draw determines the appearance of the clothing. An earlier depth draw can determine whether the body or scene behind it can be drawn. Outlines may have a separate call. Changing only the final visible color draw can leave earlier depth blocking the body. Conversely, treating every call as a color draw can send shadows or reflections into the main camera's transparent layer.

Use the following sequence when integrating a new material or investigating an unexpected fallback to the original draw in a scene.

1. **Identify the mesh first.** Find candidate calls using native `IB + first index + base vertex + index count`, then check instances, skinning source and actual material. Record the author's output index range for the submesh. Use the native range to identify the entry point and your exported range to submit geometry.
2. **Check outputs.** In the currently verified main color G-buffer family, the view formats of the five color outputs `o0` through `o4` are `26, 29, 24, 28, 34`: `R11G11B10_FLOAT`, `R8G8B8A8_UNORM_SRGB`, `R10G10B10A2_UNORM`, `R8G8B8A8_UNORM`, and `R16G16_FLOAT`, respectively. Also check the actual depth view `oD`. For example, one reflection draw has format `24` for its last output, so the main-view path above cannot be applied to it. Use your own evidence for each character and version.
3. **Separate color and auxiliary draws.** Check VS, PS, rasterizer state, depth state and target layout around the same mesh's main draw. Only a draw confirmed to contribute surface color can be `phase = 1`. Use `phase = 2` only for occluding depth or a paired outline proven to belong to the same main camera. Pure depth draws may also be used for light shadows. The absence of a color target alone does not distinguish them.
4. **Use the character's own VS callback.** Multiple character packages may register the same game VS. Before the character's existing VS callback executes its synchronous commands, set a flag local to that character namespace and clear it afterward. Use the flag only in that character's subdraw. A shader's public `filter_index` can conflict when multiple packages load. Keep character identity, outfit conditions and mesh range checks.
5. **Account for verified PS variants.** A garment's pixel shader hash may change with scene or lighting. Accept other bound PS values under the same structure only when the target mesh, VS, all color targets and depth layout uniquely identify the main color or auxiliary stage. If ambiguous, retain exact matching or the original draw. When integrating a new character, especially check reflections and similar calls in party setup.

### 6.2 Materials already using native forward transparency

For an identified native transparent pass, the character package can set fixed blending directly in the existing forward stage. Color uses the original material's calculated RGB and a fixed `opacity/255` blend factor. Color writes and existing motion output can be handled separately. Thus `100` represents a fixed weight for the selected mesh, and `255` can also represent full opacity. Existing pixel clipping, outline shape and actual geometry coverage from the original shader remain effective.

For a mask or slider, use `DrawV3` with `phase = 3` only in a verified native forward color pass (`o0` color, `o1` motion, `o2` unbound, `oD` depth). It blends this draw immediately against scene depth and preserves native motion output; white holes have no separate velocity mask. For thin fabric on interface 4 or later, use `DrawV4` once at the primary draw of a verified front/back pair: it handles both windings. Do not submit its companion again. With interface 3, the compatible fallback uses `DrawV3` for both original color draws; below 3, keep the original draws. Different forward meshes blend in game submission order.

Neither local fixed blending nor phase 3 sets `$apmi_ttl_called` or requests `Scene`/`FrameEnd` for that draw. If the same character also uses phases 1/2, keep its callbacks for those branches. If the forward pass cannot be identified, retain the original draw.

<a id="isolation"></a>

## 7. Isolation, frame timing and layer limits

### 7.1 What happens when no character calls APMITTL?

The interface 5 runtime configuration in `APMITTL.ini` contains no `[Present]`, scene `[ShaderOverride]`, or global `[ShaderRegex]`. Installing the runtime alone does not make it inspect characters. After installing a character package that uses offscreen transparency, that character has its own scene and end-of-frame notifications. If the character makes no phase 1/2 submission in the current frame, its private flag remains `0`, so the notification wrapper does not call the shared library.

Character A submitting a cape does not assign A's opacity to Character B. If A's cape covers B on screen, the final pixels naturally blend the garment with B behind it. This is normal spatial occlusion. To check isolation, find a region of B that is **not covered by A** and confirm its color, silhouette, and depth still follow the original draw. A runtime that has run may cache allocated temporary textures for reuse next time. Seeing memory still occupied is not, by itself, evidence that drawing continues during idle frames.

### 7.2 One frame of offscreen rendering (phases 1/2, interface 5 timing)

| Timing | Character mod | Shared runtime |
|---|---|---|
| Entering the selected branch | Confirm character, outfit, instance and pass. Set this draw’s arguments and `$apmi_ttl_called = 1` before calling `DrawV2`, `DrawV3` or `DrawV4`. | Phase 1 handles color; phase 2 handles its verified auxiliary draw and adds no color layer. |
| Before and after the lighting draw | A submitting character calls `Scene` with phase 4 before lighting and sends the compatibility notification afterwards. | Records the targets and retains pending layers for the armed view. |
| After the sky draw | Calls `Scene` with phase 5. | Composites once when the targets match, preserving sky depth. |
| End of frame | This character notifies `FrameEnd`, then clears its own flag. | Clear layers not consumed this frame so old geometry is not carried into the next frame or another character. |
| Object hidden in the next frame | This character's branch does not submit the mesh. | The mesh contributes no new transparent layer. |

When two character mods submit offscreen layers in one frame, the runtime queues each draw with its own indices and opacity. Scene notifications may come from both characters, but a given batch of consumed layers is composited only once. Characters do not need duplicate runtimes, shared character switches, or a separate full-screen blend for each character.

**First frame after idle.** For ordinary unmasked `DrawV2`/`DrawV3` at intermediate opacity, phases 1/2 use the original draw if the previous frame had no compatible scene event. After a compatible event, the next consecutive frame can capture color and suppress the auxiliary draw. If the current frame never composites, `FrameEnd` discards pending layers.

A masked `DrawV3` (valid `mask_channel`) and a thin `DrawV4` attempt capture on their first eligible phase 1 draw and suppress the verified phase 2 draw immediately. Without a matching composite, the captured mesh may be missing that frame. Native forward phase 3 does not wait for a previous scene event.

### 7.3 Offscreen layer budgets and overlap

**Ordinary phase 1 captures.** `DrawV2` and non-thin `DrawV3` (masked or unmasked) share four front/back color and depth pairs across characters in the batch. Each of the first four ordinary captures gets a pair; subsequent captures reuse the fourth. Count captured draws, not visible objects or phase 2 submissions.

- **Several transparent pieces separated from one another.** If the fifth piece appears in a different screen region, its own color and opacity can still be preserved.
- **Several transparent pieces overlapping at the same pixel.** The reused fourth pair of targets retains only the nearest surface for each face. Deeper transparent geometry may therefore not all participate in sorting. If a single submesh draw has multiple folded layers, the nearest depth on each face also limits how many layers remain visible.
- **Viewpoint and occlusion.** Compositing uses reverse-Z depth, filters transparent surfaces occluded by opaque geometry, then blends from far to near. The current implementation targets the confirmed single primary view. Whether different reflection cameras, other views of the same size, and shadows need special handling must be verified against their actual paths.

**Thin fabric.** Phase 1 separately retains up to 12 successful `DrawV4` captures per batch, one nearest covered surface per pixel per submission. These layers are sorted with the ordinary layers. When those slots are full or thin targets cannot be allocated, the draw falls back to the ordinary pool: both windings can contribute again and the fourth-pair overlap limit applies. Phase 3 uses neither offscreen budget.

<a id="verify"></a>

## 8. Validation and performance

### 8.1 A repeatable visual test

| Test | Procedure | Expected result or criterion |
|---|---|---|
| Object selection | Set only the cape to `0`, then restore it. | The cape disappears. The clasps and body in the same IB remain. If the whole body disappears, first check which draws the override intercepts. |
| Intermediate value | Keep the camera fixed. Set the cape to `100` and choose a background with diagonal lines, a pattern, or an edge. | Background edges remain visible. The cape retains its original material RGB, and texture bindings for unselected parts remain unchanged. |
| Multiple objects in one IB | Set cape to `128`, cuffs to `64`, and leave clasps on the original draw. | The two parts have approximately 50.2% and 25.1% single-layer surface weights respectively. The clasps return to their original occlusion. |
| Opaque depth | Move the same transparent sheet in front of and behind opaque geometry, or move the camera to create front/behind relationships. | Fragments behind opaque geometry are occluded. When the transparent sheet is in front, opaque geometry behind it remains visible. |
| Outfit changes and departure | Switch outfits several times in succession, then switch characters. | Hidden parts stop drawing. The new character does not inherit old part values, and no previous-frame ghost remains. |
| Other mods on screen | Install packages for Characters A and B. First let only A use TTL, then have both submit different values. | B keeps its original draw when it does not use TTL. Both callers keep their own opacity; offscreen layers blend by depth, and different forward submissions blend in game order. |
| Scene and distance | Check the character screen, party setup, and open world. Walk closer and farther once each. | Record which recognized pass works. If only one scene falls back to opaque, check the routing for that frame. |

**Comparable offline results.** In the APMI 1.2.2.26 WARP test, with only the Interface 2 runtime installed and no character invocation, TTL executed `0` runtime commands. The 109 D3D calls observed were identical in order to those in the control run without APMITTL. With A set to `128` and B idle, the red channel read back from A's pixel over a blue background was `0.50195`, and the depth of the native green pixel on the other side remained `0.8`. With A set to `128`, B set to `64`, and the two overlapping, the same layer batch was composited only once. A character's visible effect at `100` has also been confirmed in-game. These results separately demonstrate interface isolation, pixel blending, and the corresponding in-game scene. Every camera angle, every combination of mods, and in-game frame rate for each specific character still need to be tested separately.

### 8.2 Where the overhead comes from

When an ordinary garment uses the offscreen path, one selected primary color submesh draw submits **four geometry draws**: front-face color, front-face opacity, back-face color, and back-face opacity. Color uses the game's original material. Opacity is written using a separate pixel shader with an equal-depth test. The scene stage also reads depth and performs full-screen compositing. Changing `100` to `64` changes the blend weight. Both are intermediate values and use the same type of path.

In the ordinary phase 1 pool, a front-and-back pair includes two `R16G16B16A16_FLOAT` color textures at 8 bytes per pixel each, and two `R32_TYPELESS` depth textures at 4 bytes per pixel each. At single-sample, single-mip, the estimate is **width × height × 24 bytes per pair**. At `2560 × 1440`, that is about `84.4 MiB`. Four pairs are about `337.5 MiB`. This is private target capacity calculated from the formats. Actual allocation is on demand, and driver usage, bandwidth, and game frame time require measurement.

To investigate frame rate, keep resolution, camera, scene, effects, and other mods the same. First measure the original draw, then enable one intermediate-opacity garment only, and finally add garments one at a time. For each group, record frame time after startup and configuration reload have stabilized. Full FrameAnalysis reads back data and writes to disk. Real-time probes may also add overhead. Keep both separate from frame-rate measurements during normal play. If there are too many overlapping layers, first look for duplicate meshes or duplicate submissions. Merge draws only when material, outfit condition, parameters, and contiguous index ranges are all the same.

<a id="troubleshooting"></a>

## 9. Troubleshooting

| Symptom | Check first | How to isolate it |
|---|---|---|
| Setting `100` still looks the same as `255` | The final character INI and the actual draw branch | Trace the visible mesh’s actual branch: fixed offscreen `DrawV2`, mask/slider `DrawV3`, thin `DrawV4` (or its version fallback), or local forward blending. A stored `100` alone does not prove a draw used it. |
| Can hide the target, but semi-transparency does not work | Interface version and scene callbacks | Check the installed interface and actual phase. For phases 1/2 verify the submission flag, the lighting/sky hooks and matching targets for interface 5, then `Present post` cleanup. For phase 3 check the forward color/motion/depth layout and immediate blend; local fixed blending needs no TTL call. |
| Works on the character screen, not in the open world | VS, PS, output layout, and DSV for the same target submesh in the failing frame | Check for a new PS variant or another LOD. If the new layout cannot be reliably distinguished from known stages, keep the fallback and gather more evidence. |
| Works with one character installed, fails when another is added | Character namespace and `filter_index` on shared shaders | Check whether the same hash is registered by multiple packages. An unnumbered section parsed later may also change the result. Use a character-private VS marker to confirm the actual caller. Merge or isolate scene notifications as described in 5.5. |
| A solid garment is still drawn over the transparent garment | Actual draw count for the same index range | Check for a second original draw after the selected `DrawV2`/`DrawV3`/`DrawV4` or local forward blend, or a second visible outfit/mod drawing the same geometry. For forward `DrawV4`, check that the paired secondary color draw did not blend again. |
| Fabric is visible, but the body behind it has gaps or a solid outline appears at its edges | Body geometry and earlier depth or outline passes | First confirm that the body really exists under the garment. Then find which draw wrote occluding depth or the outline. Route only the confirmed corresponding auxiliary branch into Stage 2. |
| Shadow remains after setting `0` | Independent shadow draw and duplicate model | Check whether the shadow path for the same object is still being submitted. Ordinary shadows for intermediate opacity can continue to follow the game's behavior. |
| Several layers of gauze look normal from the front, but show fewer layers after turning around | Captured draw count, double-sided structure, and overlap depth | Count ordinary phase 1 captures (the fifth shares pair four) separately from thin captures (12 independent slots, then ordinary fallback). Check same-winding folds, duplicate geometry and camera. For phase 3, inspect native submission order. |
| Re-exporting or replacing a character package restores the original behavior | The actual delivered `mod.ini`, subdirectory, and interface version | If the manual edit was made to a generated file, re-export may overwrite it. Keep the integration in your own generation process or source configuration, then recheck the actual draw entry points and any offscreen callbacks in the delivered package. |
| Concern that the runtime still runs after installing it by itself | Distinguish runtime-only installation from an installed character package that calls it | The shared library has no per-frame entry point when installed alone. Offscreen callbacks notify the runtime only after a phase 1/2 submission in the current frame. A phase-3-only character calls the runtime at its draw instead. Previously allocated textures may still be cached. |

**A real case where `100` had no effect.** The target mesh had been exported correctly, with an index count of `54114`. In the failing frame, the PS changed for both the main color and the paired outline. The character package's existing condition did not include the new PS, so both draws used ordinary `DrawIndexed`. Another character on screen also registered the same VS, making the shared VS index unsuitable for identifying the caller by itself. After switching to a per-character callback flag and checking the output layout that distinguished the stages, `100` worked on that object. In a similar case, first check “which command did the target mesh actually execute?” and then decide whether to change the pass conditions, installation path, or the value.

**What information is most helpful when reporting an issue?** State the runtime interface and loader versions, scene, target part, expected value, and what appears on screen. Include the original draw parameters for the part, the modified character branch, scene and frame-end callbacks if using phases 1/2, and the target-call excerpt from any existing log. A screenshot that shows both the transparent object and a background edge makes it easier to distinguish texture see-through from actual blending. If an existing log fully records the target draw, an interrupted later dump does not prevent analyzing that record first.

<a id="source"></a>

## 10. Source files

The paths below are relative to this workspace’s [interface 5 runtime](../APMITTL/). Check the files in a downloaded archive separately (§1).

| File | Where to start |
|---|---|
| [APMITTL.ini](../APMITTL/APMITTL.ini) | `DrawV2`, `DrawV3` and `DrawV4` dispatch draws. `CommandListCapture` and `CommandListCaptureThin` handle phase 1; `CommandListForward` and `CommandListThinForward` handle phase 3. `Scene` and `FrameEnd` serve offscreen submissions. |
| [shaders/opacity.hlsl](../APMITTL/shaders/opacity.hlsl) | Writes uniform draw opacity into the private target’s alpha. |
| [shaders/masked_opacity.hlsl](../APMITTL/shaders/masked_opacity.hlsl) | Samples the selected channel at the primary UV and chooses draw opacity or zero using the binary threshold. |
| [shaders/composite.hlsl](../APMITTL/shaders/composite.hlsl) | Tests ordinary layers against scene depth and blends them from far to near. |
| [shaders/forward_composite.hlsl](../APMITTL/shaders/forward_composite.hlsl) | Composites an ordinary forward capture immediately in phase 3. |
| [shaders/thin_resolve.hlsl](../APMITTL/shaders/thin_resolve.hlsl) | Compares both windings per pixel and stores the nearest covered surface’s color and depth. |
| [shaders/thin_encoding.hlsli](../APMITTL/shaders/thin_encoding.hlsli) | Shared HDR color packing and unpacking for thin resolve and composite. |
| [shaders/thin_composite.hlsl](../APMITTL/shaders/thin_composite.hlsl) | Composites the thin and ordinary layers captured in phase 1 at the scene callback, or a single thin submission immediately in phase 3. |

Keep mesh selection, the five geometry arguments and pass checks in the character mod. Add scene and frame-end callbacks only for offscreen phases 1/2. Phase 3 blends immediately; local fixed forward blending needs no TTL entry point.
