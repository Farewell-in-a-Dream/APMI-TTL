// R11G11B10 unsigned float layout, paired with full-precision reversed Z in
// the second component of the R32G32_UINT surface. The source RGB is HDR.
uint PackThinColor(float3 color)
{
    uint3 halfBits = f32tof16(clamp(color, 0.0, float3(65024.0, 65024.0, 64512.0)));
    uint3 packed = (halfBits + uint3(8, 8, 16)) >> uint3(4, 4, 5);
    return packed.x | (packed.y << 11) | (packed.z << 22);
}

float3 UnpackThinColor(uint packed)
{
    return f16tof32(uint3((packed & 2047) << 4,
                         ((packed >> 11) & 2047) << 4,
                         (packed >> 22) << 5));
}
