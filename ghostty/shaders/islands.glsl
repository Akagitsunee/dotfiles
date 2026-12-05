// Ghostty custom shader: rounded corners for Neovim's islands_dark theme
// (nvim/lua/themes/islands_dark.lua), like JetBrains' Islands UI.
//
// A terminal can only draw square cells, so this works on the finished frame:
// a pixel in a panel colour (editor or project view) that sits in a corner,
// with the frame colour on both sides of it, is blended into the frame colour
// along a circle. Every other pixel passes through unchanged, so the shader
// does nothing outside Neovim or with other themes.
//
// Keep the three colours below in sync with islands_dark.lua.
const vec3 FRAME = vec3(38.0, 40.0, 44.0) / 255.0; // #26282C window, gaps, bars
const vec3 ISLAND_A = vec3(25.0, 26.0, 28.0) / 255.0; // #191A1C project view
const vec3 ISLAND_B = vec3(30.0, 31.0, 34.0) / 255.0; // #1E1F22 editor
const float RADIUS = 12.0; // in device pixels

bool same(vec3 a, vec3 b) { return all(lessThan(abs(a - b), vec3(1.5 / 255.0))); }

// With background-opacity < 1 the frame may arrive premultiplied; undo that.
vec3 at(vec2 p) {
  vec4 c = texture(iChannel0, p / iResolution.xy);
  return c.a > 0.0 ? c.rgb / c.a : c.rgb;
}

// Beyond the window edge counts as frame, so panels round off there too.
bool frameAt(vec2 p) {
  if (p.x < 0.0 || p.y < 0.0 || p.x >= iResolution.x || p.y >= iResolution.y) return true;
  return same(at(p), FRAME);
}

// Distance in pixels to the first frame pixel along dir, or 1e4 if none within RADIUS.
float reach(vec2 p, vec2 dir) {
  for (float i = 1.0; i <= RADIUS; i += 1.0) {
    if (frameAt(p + dir * i)) return i;
  }
  return 1e4;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec4 color = texture(iChannel0, fragCoord / iResolution.xy);
  fragColor = color;
  vec3 rgb = at(fragCoord);
  if (!same(rgb, ISLAND_A) && !same(rgb, ISLAND_B)) return;

  float coverage = 1.0;
  for (int i = 0; i < 4; i++) {
    vec2 s = vec2(i < 2 ? -1.0 : 1.0, (i == 0 || i == 2) ? -1.0 : 1.0);
    float a = reach(fragCoord, vec2(s.x, 0.0));
    if (a > RADIUS) continue;
    float b = reach(fragCoord, vec2(0.0, s.y));
    if (b > RADIUS) continue;
    // Only convex corners: frame diagonally beyond both edges.
    if (!frameAt(fragCoord + s * vec2(a, b))) continue;
    vec2 center = fragCoord + s * (vec2(a, b) - 0.5 - RADIUS);
    float d = length(fragCoord - center);
    coverage = min(coverage, clamp(RADIUS - d + 0.5, 0.0, 1.0));
  }
  if (coverage < 1.0) fragColor = vec4(mix(FRAME, rgb, coverage) * (color.rgb == rgb ? 1.0 : color.a), color.a);
}
