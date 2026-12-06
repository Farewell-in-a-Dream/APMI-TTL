Texture1D<float4> IniParams : register(t120);
Texture2D<float4> TransparencyMask : register(t117);

// The native APMI VS reserves o0 for position and packs the primary material
// UV in o1.xy (TEXCOORD0). Keep its register when linking the replacement PS.
float4 main(float4 position : SV_Position, float4 uv : TEXCOORD0) : SV_Target0
{
    float2 settings = IniParams.Load(int2(180, 0)).xy;
    uint width, height;
    TransparencyMask.GetDimensions(width, height);
    uint2 pixel = uint2(frac(uv.xy) * float2(width, height));
    float4 mask = TransparencyMask.Load(int3(pixel, 0));
    float opacity = mask[(uint)settings.y] < 0.5 ? settings.x : 0.0;
    return float4(0.0, 0.0, 0.0, opacity);
}
