// edworld+ (fork sha1071/edworld): the picture before the clouds, drawn a quarter as wide and high into edworld's own
// target (then its mips), for the air's colour in clouds3d.hlsl. Drawn, not copied: a copy of the picture was taken by
// EDAA for the game's own and its anti-aliasing ran early, the picture shaking (2026-12-25). t0 is the picture.
Texture2D<float4> picture : register(t0);

struct ps_in
  {
  float4 pos : SV_POSITION;
  };

// one triangle over the whole viewport
ps_in vs_main(uint id : SV_VertexID)
  {
  ps_in output;
  float2 uv = float2((id << 1) & 2, id & 2);
  output.pos = float4(uv * float2(2.f, -2.f) + float2(-1.f, 1.f), 0.f, 1.f);
  return output;
  }

// each pixel the mean of four of the sixteen under it
float4 ps_main(ps_in input) : SV_TARGET
  {
  uint width, height;
  picture.GetDimensions(width, height);
  int2 most = int2(width, height) - 1;
  int2 base = int2(input.pos.xy) * 4;
  float3 sum = 0.f;
  [unroll]
  for(int y = 0; y != 2; ++y)
    [unroll]
    for(int x = 0; x != 2; ++x)
      sum += picture.Load(int3(min(base + int2(1 + 2 * x, 1 + 2 * y), most), 0)).rgb;
  return float4(max(sum * 0.25f, 0.f), 1.f);
  }
