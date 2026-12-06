Texture1D<float4> IniParams : register(t120);

#ifdef VERTEX_SHADER
float4 main(uint vertex : SV_VertexID) : SV_Position
{
    return float4(vertex == 2 ? 3.0 : -1.0, vertex == 1 ? 3.0 : -1.0, 0.0, 1.0);
}
#endif

#ifdef PIXEL_SHADER
static const uint SurfaceCount = 8;

#ifdef THIN_COMPOSITE
#include "thin_encoding.hlsli"

static const uint ThinCount = 12;
static const uint TotalCount = SurfaceCount + ThinCount;
Texture2D<uint2> ThinSurface[ThinCount] : register(t80);
#else
static const uint TotalCount = SurfaceCount;
#endif

// Each pair stores its nearest front and back surfaces. The final pair is shared if full.
// The scene and layer depth buffers use reversed Z.
Texture2D<float4> LayerColor[SurfaceCount] : register(t100);
Texture2D<float> LayerDepth[SurfaceCount] : register(t108);
Texture2D<float> SceneDepth : register(t116);

float4 main(float4 position : SV_Position) : SV_Target0
{
    int3 pixel = int3(position.xy, 0);
    float opaqueDepth = SceneDepth.Load(pixel);
    float3 settings = IniParams.Load(int2(180, 0)).xyz;
    uint usedSurfaces = (uint)settings.x * 2;
    float depth[TotalCount];
    float4 surface[TotalCount];

    [unroll]
    for (uint i = 0; i < SurfaceCount; ++i)
    {
        depth[i] = 0.0;
        surface[i] = 0.0;
        if (i < usedSurfaces)
        {
            float layerDepth = LayerDepth[i].Load(pixel);
            if (layerDepth > opaqueDepth)
            {
                depth[i] = layerDepth;
                surface[i] = LayerColor[i].Load(pixel);
            }
        }
    }

#ifdef THIN_COMPOSITE
    uint usedThin = (uint)settings.y;
    bool forward = settings.z != 0.0;
    // Each thin result represents a distinct draw. Even when two thin
    // meshes overlap they both enter the same per-pixel depth order.
    if (usedThin > 0)
    {
        [unroll]
        for (uint i = 0; i < ThinCount; ++i)
        {
            uint slot = SurfaceCount + i;
            depth[slot] = 0.0;
            surface[slot] = 0.0;
            if (i < usedThin)
            {
                uint2 packed = ThinSurface[i].Load(pixel);
                float layerDepth = asfloat(packed.y);
                if (layerDepth > 0.0 && (forward ? layerDepth >= opaqueDepth : layerDepth > opaqueDepth))
                {
                    float alpha = IniParams.Load(int2(181 + i / 4, 0))[i % 4];
                    depth[slot] = layerDepth;
                    surface[slot] = float4(UnpackThinColor(packed.x), alpha);
                }
            }
        }
    }

    uint activeCount = SurfaceCount + usedThin;
    [loop]
    for (uint ordered = 1; ordered < activeCount; ++ordered)
    {
        float layerDepth = depth[ordered];
        float4 layerColor = surface[ordered];
        uint slot = ordered;
        [loop]
        while (slot > 0)
        {
            if (depth[slot - 1] <= layerDepth)
                break;
            depth[slot] = depth[slot - 1];
            surface[slot] = surface[slot - 1];
            --slot;
        }
        depth[slot] = layerDepth;
        surface[slot] = layerColor;
    }
#else
    static const uint activeCount = SurfaceCount;
    [unroll]
    for (uint end = SurfaceCount - 1; end > 0; --end)
    {
        [unroll]
        for (uint adjacent = 0; adjacent < end; ++adjacent)
        {
            if (depth[adjacent] > depth[adjacent + 1])
            {
                float previousDepth = depth[adjacent];
                float4 previousSurface = surface[adjacent];
                depth[adjacent] = depth[adjacent + 1];
                surface[adjacent] = surface[adjacent + 1];
                depth[adjacent + 1] = previousDepth;
                surface[adjacent + 1] = previousSurface;
            }
        }
    }
#endif

    float3 color = 0.0;
    float transmission = 1.0;
#ifdef THIN_COMPOSITE
    [loop]
#else
    [unroll]
#endif
    for (uint layer = 0; layer < activeCount; ++layer)
    {
        float alpha = saturate(surface[layer].a);
        color = lerp(color, surface[layer].rgb, alpha);
        transmission *= 1.0 - alpha;
    }

    if (transmission == 1.0)
        discard;

    // The hardware blends the accumulated premultiplied color over the target.
    return float4(color, transmission);
}
#endif
