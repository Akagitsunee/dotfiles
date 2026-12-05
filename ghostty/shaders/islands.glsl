// Ghostty custom shader: rounded corners for Neovim's islands_dark theme
// (nvim/lua/themes/islands_dark.lua), like JetBrains' Islands UI.
//
// A terminal can only draw square cells, so this works on the finished frame.
// A pixel in one of the two panel colours that sits in a corner, with the
// frame colour on both sides of it, is blended into the frame along a circle.
// The window edge counts as frame, but only next to real frame pixels, so a
// plain shell (the panel colour is also the terminal background) keeps its
// corners. Every other pixel passes through unchanged.
//
// Keep the colours in sync with islands_dark.lua.
const vec3 FRAME = vec3(19.0, 20.0, 22.0) / 255.0; // #131416 statusline_bg
const vec3 PANEL_A = vec3(25.0, 26.0, 28.0) / 255.0; // #191A1C project view
const vec3 PANEL_B = vec3(30.0, 31.0, 34.0) / 255.0; // #1E1F22 editor
const float RADIUS = 12.0; // in device pixels

bool same(vec3 a, vec3 b) { return all(lessThan(abs(a - b), vec3(1.5 / 255.0))); }

vec3 at(vec2 p) { return texture(iChannel0, p / iResolution.xy).rgb; }

bool inside(vec2 p) { return p.x >= 0.0 && p.y >= 0.0 && p.x < iResolution.x && p.y < iResolution.y; }

// Distance in pixels to the frame (or the window edge) along dir, or 1e4 if
// neither is within RADIUS. edge says which one it was.
float reach(vec2 p, vec2 dir, out bool edge) {
  edge = false;
  for (float i = 1.0; i <= RADIUS; i += 1.0) {
    vec2 q = p + dir * i;
    if (!inside(q)) { edge = true; return i; }
    if (same(at(q), FRAME)) return i;
  }
  return 1e4;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec4 color = texture(iChannel0, fragCoord / iResolution.xy);
  fragColor = color;
  if (!same(color.rgb, PANEL_A) && !same(color.rgb, PANEL_B)) return;

  for (int i = 0; i < 4; i++) {
    vec2 s = vec2(i < 2 ? -1.0 : 1.0, (i == 0 || i == 2) ? -1.0 : 1.0);
    bool edgeX, edgeY;
    float a = reach(fragCoord, vec2(s.x, 0.0), edgeX);
    if (a > RADIUS) continue;
    float b = reach(fragCoord, vec2(0.0, s.y), edgeY);
    if (b > RADIUS || (edgeX && edgeY)) continue;
    // Only convex corners: frame (or the edge) diagonally beyond both sides.
    vec2 diagonal = fragCoord + s * vec2(a, b);
    if (inside(diagonal) && !same(at(diagonal), FRAME)) continue;
    vec2 center = fragCoord + s * (vec2(a, b) - 0.5 - RADIUS);
    float coverage = clamp(RADIUS - length(fragCoord - center) + 0.5, 0.0, 1.0);
    fragColor = vec4(mix(FRAME, color.rgb, coverage), color.a);
    return;
  }
}
