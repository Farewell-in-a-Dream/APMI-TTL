Texture1D<float4> IniParams : register(t120);

#ifdef VERTEX_SHADER
float4 main(uint vertex : SV_VertexID) : SV_Position
{
    return float4(vertex == 2 ? 3.0 : -1.0, vertex == 1 ? 3.0 : -1.0, 0.0, 1.0);
}
#endif

#ifdef PIXEL_SHADER
static const uint SurfaceCount = 8;

// Each pair stores its nearest front and back surfaces. The final pair is shared if full.
// The scene and layer depth buffers use reversed Z.
Texture2D<float4> LayerColor[SurfaceCount] : register(t100);
Texture2D<float> LayerDepth[SurfaceCount] : register(t108);
Texture2D<float> SceneDepth : register(t116);

float4 main(float4 position : SV_Position) : SV_Target0
{
    int3 pixel = int3(position.xy, 0);
    float opaqueDepth = SceneDepth.Load(pixel);
    uint usedSurfaces = (uint)IniParams.Load(int2(180, 0)).x * 2;
    float depth[SurfaceCount];
    float4 surface[SurfaceCount];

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

    float3 color = 0.0;
    float transmission = 1.0;
    [unroll]
    for (uint layer = 0; layer < SurfaceCount; ++layer)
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
