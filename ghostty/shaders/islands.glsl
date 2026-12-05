// Ghostty custom shader: rounded corners for Neovim's islands_dark theme
// (nvim/lua/themes/islands_dark.lua), like JetBrains' Islands UI.
//
// A terminal can only draw square cells, so this works on the finished frame.
// Neovim draws the editor and the project view in solid panel colours and
// leaves the space between them on the terminal background (frosted through
// background-opacity and blur). A panel pixel that sits in a corner, with
// background on both sides of it, is blended into the background along a
// circle. Every other pixel passes through unchanged, so the shader does
// nothing outside Neovim or with other themes.
//
// Keep the panel colours in sync with islands_dark.lua.
const vec3 PANEL_A = vec3(25.0, 26.0, 28.0) / 255.0; // #191A1C project view
const vec3 PANEL_B = vec3(30.0, 31.0, 34.0) / 255.0; // #1E1F22 editor
const float RADIUS = 12.0; // in device pixels

bool same(vec3 a, vec3 b) { return all(lessThan(abs(a - b), vec3(1.5 / 255.0))); }

// Background pixels may arrive with alpha < 1 (background-opacity), possibly
// premultiplied; compare their colour without it.
vec3 unpremultiplied(vec4 c) { return c.a > 0.0 ? c.rgb / c.a : c.rgb; }

vec4 at(vec2 p) { return texture(iChannel0, p / iResolution.xy); }

bool inside(vec2 p) { return p.x >= 0.0 && p.y >= 0.0 && p.x < iResolution.x && p.y < iResolution.y; }

// Beyond the window edge counts as background, so panels round off there too.
bool backgroundAt(vec2 p) {
  if (!inside(p)) return true;
  vec4 c = at(p);
  return same(c.rgb, iBackgroundColor) || same(unpremultiplied(c), iBackgroundColor);
}

// Distance in pixels to the first background pixel along dir, or 1e4 if none within RADIUS.
float reach(vec2 p, vec2 dir) {
  for (float i = 1.0; i <= RADIUS; i += 1.0) {
    if (backgroundAt(p + dir * i)) return i;
  }
  return 1e4;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec4 color = at(fragCoord);
  fragColor = color;
  vec3 rgb = unpremultiplied(color);
  if (!same(rgb, PANEL_A) && !same(rgb, PANEL_B)) return;

  for (int i = 0; i < 4; i++) {
    vec2 s = vec2(i < 2 ? -1.0 : 1.0, (i == 0 || i == 2) ? -1.0 : 1.0);
    float a = reach(fragCoord, vec2(s.x, 0.0));
    if (a > RADIUS) continue;
    float b = reach(fragCoord, vec2(0.0, s.y));
    if (b > RADIUS) continue;
    // Only convex corners: background diagonally beyond both edges.
    vec2 diagonal = fragCoord + s * vec2(a, b);
    if (!backgroundAt(diagonal)) continue;
    vec2 center = fragCoord + s * (vec2(a, b) - 0.5 - RADIUS);
    float coverage = clamp(RADIUS - length(fragCoord - center) + 0.5, 0.0, 1.0);
    // Blend towards the actual background pixel (with its alpha), or towards
    // full transparency at the window edge.
    vec4 background = inside(diagonal) ? at(diagonal) : vec4(0.0);
    fragColor = mix(background, color, coverage);
    return;
  }
}
