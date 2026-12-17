const vec3 FRAME = vec3(19.0, 20.0, 22.0) / 255.0;
const vec3 TOOL_WINDOW = vec3(25.0, 26.0, 28.0) / 255.0;
const vec3 EDITOR = vec3(30.0, 31.0, 34.0) / 255.0;
const float RADIUS_PX = 12.0;

bool same(vec3 a, vec3 b) { return all(lessThan(abs(a - b), vec3(1.5 / 255.0))); }

vec3 at(vec2 p) { return texture(iChannel0, p / iResolution.xy).rgb; }

bool inside(vec2 p) { return p.x >= 0.0 && p.y >= 0.0 && p.x < iResolution.x && p.y < iResolution.y; }

bool frameOrOutside(vec2 p) { return !inside(p) || same(at(p), FRAME); }

float reach(vec2 p, vec2 dir, out bool edge) {
  edge = false;
  for (float i = 1.0; i <= RADIUS_PX; i += 1.0) {
    vec2 q = p + dir * i;
    if (!inside(q)) { edge = true; return i; }
    if (same(at(q), FRAME)) return i;
  }
  return RADIUS_PX + 1.0;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec4 color = texture(iChannel0, fragCoord / iResolution.xy);
  fragColor = color;
  if (!same(color.rgb, TOOL_WINDOW) && !same(color.rgb, EDITOR)) return;

  for (int i = 0; i < 4; i++) {
    vec2 s = vec2(i < 2 ? -1.0 : 1.0, (i == 0 || i == 2) ? -1.0 : 1.0);
    bool edgeX, edgeY;
    float a = reach(fragCoord, vec2(s.x, 0.0), edgeX);
    if (a > RADIUS_PX) continue;
    float b = reach(fragCoord, vec2(0.0, s.y), edgeY);
    if (b > RADIUS_PX || (edgeX && edgeY)) continue;
    vec2 diagonal = fragCoord + s * vec2(a, b);
    if (!frameOrOutside(diagonal)) continue;
    vec2 center = fragCoord + s * (vec2(a, b) - 0.5 - RADIUS_PX);
    float coverage = clamp(RADIUS_PX - length(fragCoord - center) + 0.5, 0.0, 1.0);
    fragColor = vec4(mix(FRAME, color.rgb, coverage), color.a);
    return;
  }
}
