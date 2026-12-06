Texture2D<float4> SurfaceColor : register(t100);
Texture2D<float> SurfaceDepth : register(t108);
Texture2D<float> SceneDepth : register(t116);

float4 main(float4 position : SV_Position) : SV_Target0
{
    int3 pixel = int3(position.xy, 0);
    float4 surface = SurfaceColor.Load(pixel);
    surface.a *= SurfaceDepth.Load(pixel) >= SceneDepth.Load(pixel);
    return surface;
}
