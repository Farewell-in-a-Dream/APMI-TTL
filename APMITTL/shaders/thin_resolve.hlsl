#include "thin_encoding.hlsli"

Texture2D<float4> FrontColor : register(t100);
Texture2D<float4> BackColor : register(t101);
Texture2D<float> FrontDepth : register(t108);
Texture2D<float> BackDepth : register(t109);

uint2 main(float4 position : SV_Position) : SV_Target0
{
    int3 pixel = int3(position.xy, 0);
    float4 front = FrontColor.Load(pixel);
    float4 back = BackColor.Load(pixel);
    float frontDepth = front.a > 0.0 ? FrontDepth.Load(pixel) : 0.0;
    float backDepth = back.a > 0.0 ? BackDepth.Load(pixel) : 0.0;
    float depth = max(frontDepth, backDepth);
    float3 color = frontDepth >= backDepth ? front.rgb : back.rgb;
    return uint2(PackThinColor(color), asuint(depth));
}
