Texture1D<float4> IniParams : register(t120);

// The RGB write mask is off. The identical geometry and an EQUAL depth
// test select the surface whose color was just captured by the game PS.
float4 main() : SV_Target0
{
    return float4(0.0, 0.0, 0.0, IniParams.Load(int2(180, 0)).x);
}
