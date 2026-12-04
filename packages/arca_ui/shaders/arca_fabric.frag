#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec4 uBase;
uniform vec4 uAccent;
uniform vec4 uSecondaryAccent;
uniform vec4 uHighlight;
uniform float uMode; // 0 = atmospheric, 1 = aurora, 2 = ceramic, 3 = halo, 4 = reactive
uniform vec2 uPointer; // local pixel position of pointer
uniform float uPointerStrength; // 0.0 (idle) -> 1.0 (hover) -> 1.35 (pressed)
uniform float uRadius; // corner radius in logical pixels
uniform float uPressPulse; // 0.0 -> 1.0 expanding tap wave

out vec4 fragColor;

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float sdRoundedBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 uv = clamp(pos / max(uSize, vec2(1.0)), 0.0, 1.0);
  vec3 rgb = uBase.rgb;
  // Subtle 8-bit anti-banding dither only (imperceptible as texture).
  float dither = (hash12(floor(pos)) - 0.5) * 0.006;

  if (uMode < 0.5) {
    // 0: Atmospheric Silk Wash
    float d1 = smoothstep(0.95, 0.0, length(uv - vec2(0.15, 0.12)));
    float d2 = smoothstep(1.00, 0.0, length(uv - vec2(0.88, 0.88)));
    rgb = mix(rgb, uAccent.rgb, d1 * 0.52);
    rgb = mix(rgb, uHighlight.rgb, d2 * 0.28 * uHighlight.a);
  } else if (uMode < 1.5) {
    // 1: Aurora Mesh (curved 3-tone wellness wash)
    float wave = sin(uv.x * 3.14159265 + uv.y * 1.4) * 0.14;
    float t1 = smoothstep(0.0, 0.85, uv.x * 0.72 + (1.0 - uv.y) * 0.38 + wave);
    float t2 = smoothstep(0.95, 0.15, length(uv - vec2(0.82, 0.82)));
    rgb = mix(rgb, uAccent.rgb, t1 * 0.58);
    rgb = mix(rgb, uSecondaryAccent.rgb, t2 * 0.55);
  } else if (uMode < 2.5) {
    // 2: Satin Ceramic (smooth studio-lit pillowed contour, zero noise)
    float dome = 1.0 - length((uv - vec2(0.5, 0.36)) * vec2(1.15, 1.65));
    dome = smoothstep(0.0, 1.0, clamp(dome, 0.0, 1.0));
    float topRim = smoothstep(4.0, 0.0, pos.y) * 0.22;
    float bottomEdge = smoothstep(uSize.y - 6.0, uSize.y, pos.y) * 0.09;
    rgb = mix(rgb, uHighlight.rgb, (dome * 0.24 + topRim) * uHighlight.a);
    rgb = mix(rgb, uAccent.rgb, bottomEdge * 0.35);
    rgb -= vec3(bottomEdge * 0.35);
  } else if (uMode < 3.5) {
    // 3: Edge-Lit Halo (calm matte center with soft chromatic corner aura)
    float cornerGlow = smoothstep(0.90, 0.0, length((uv - vec2(0.92, 0.15)) * vec2(1.0, 1.35)));
    float rimFade = smoothstep(0.65, 1.0, max(abs(uv.x - 0.5) * 2.0, abs(uv.y - 0.5) * 2.0));
    rgb = mix(rgb, uAccent.rgb, cornerGlow * 0.45 + rimFade * 0.12);
    rgb = mix(rgb, uSecondaryAccent.rgb, pow(cornerGlow, 2.0) * 0.30);
  } else {
    // 4: Interactive Pointer-Reactive Light (rounded-SDF rim + tap pulse)
    vec2 halfSize = uSize * 0.5;
    float r = clamp(uRadius, 0.0, min(halfSize.x, halfSize.y));
    float edgeDist = max(0.0, -sdRoundedBox(pos - halfSize, halfSize, r));

    float radius = max(min(uSize.x, uSize.y) * 1.55, 108.0);
    float dist = length(pos - uPointer);
    float spot = smoothstep(radius, 0.0, dist);
    float core = smoothstep(radius * 0.45, 0.0, dist);

    // Rounded-contour rim light that catches the edge near the pointer.
    float rim = smoothstep(3.2, 0.0, edgeDist) * (0.12 + spot * 0.88);

    // Expanding luminous wave on pointer-down.
    float pulse = 0.0;
    if (uPressPulse > 0.001 && uPressPulse < 0.999) {
      float pulseRadius = uPressPulse * max(uSize.x, uSize.y) * 0.9;
      float band = (dist - pulseRadius) / 20.0;
      pulse = exp(-band * band) * (1.0 - uPressPulse) * 0.42;
    }

    float strength = uPointerStrength;
    float ambientTop = smoothstep(2.5, 0.0, edgeDist) * (1.0 - uv.y) * 0.16;
    rgb = mix(rgb, uAccent.rgb, clamp((spot * 0.48 + pulse * 0.7) * strength + pulse * 0.25, 0.0, 0.8));
    rgb = mix(rgb, uHighlight.rgb, clamp(((core * 0.34 + rim * 0.52) * strength + pulse * 0.55 + ambientTop) * uHighlight.a, 0.0, 0.9));
  }

  vec3 finalRgb = clamp(rgb + vec3(dither), 0.0, 1.0);
  float alpha = uBase.a;
  fragColor = vec4(finalRgb * alpha, alpha);
}
