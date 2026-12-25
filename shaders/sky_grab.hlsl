// edworld+ (fork sha1071/edworld): the picture before the clouds, drawn a quarter as wide and high into edworld's own
// target (then its mips), for the air's colour in clouds3d.hlsl. Drawn, not copied: a copy of the picture was taken by
// EDAA for the game's own and its anti-aliasing ran early, the picture shaking (2026-12-25). t0 is the picture, t1 the
// scene's depth (reversed, 0 = the sky): only the sky counts, its share in alpha, so the mips average the sky alone
// (colour / alpha) and the air's colour no longer jumps where a look lands on the ground (2026-12-25)
Texture2D<float4> picture : register(t0);
Texture2D<float> scene_depth : register(t1);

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

// each pixel four of the sixteen under it, the sky among them: its colour times its share, and the share
float4 ps_main(ps_in input) : SV_TARGET
  {
  uint width, height, depth_width, depth_height;
  picture.GetDimensions(width, height);
  scene_depth.GetDimensions(depth_width, depth_height);
  int2 most = int2(width, height) - 1;
  int2 depth_most = int2(depth_width, depth_height) - 1;
  float2 to_depth = float2(depth_width, depth_height) / float2(width, height);
  int2 base = int2(input.pos.xy) * 4;
  float3 sum = 0.f;
  float sky = 0.f;
  [unroll]
  for(int y = 0; y != 2; ++y)
    [unroll]
    for(int x = 0; x != 2; ++x)
      {
      int2 at = min(base + int2(1 + 2 * x, 1 + 2 * y), most);
      float open = scene_depth.Load(int3(min(int2(at * to_depth), depth_most), 0)) <= 0.f ? 1.f : 0.f;
      sum += max(picture.Load(int3(at, 0)).rgb, 0.f) * open;
      sky += open;
      }
  return float4(sum, sky) * 0.25f;
  }
