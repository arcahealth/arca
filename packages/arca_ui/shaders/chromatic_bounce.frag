#version 460 core

#include <flutter/runtime_effect.glsl>

// Receiver geometry & material properties (floats 0..11)
uniform vec2 uSize;
uniform float uRadius;
uniform vec4 uBaseColor;
uniform float uReflectivity;
uniform float uRimIntensity;
uniform float uBevelWidth;
uniform float uFalloffRadius;
uniform float uEmitterCount;

// Up to 8 local-space emitters (floats 12..107)
// uEmitterRect[i]: (center.x, center.y, halfW, halfH) in receiver-local logical px
uniform vec4 uEmitterRect[8];
// uEmitterMeta[i]: (cornerRadius, falloffRadius, intensity, mode)
//   mode < 0.5  -> point / pill / child / sibling / behind-card lantern
//   mode >= 0.5 -> enclosing surrounding container (outer container -> inner card rim)
uniform vec4 uEmitterMeta[8];
// uEmitterColor[i]: non-premultiplied sRGB RGBA
uniform vec4 uEmitterColor[8];

out vec4 fragColor;

const int kMaxEmitters = 8;

vec3 srgbToLinear(vec3 c) {
  return pow(max(c, vec3(0.0)), vec3(2.2));
}

vec3 linearToSrgb(vec3 c) {
  return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2));
}

float luminance(vec3 linearRgb) {
  return dot(linearRgb, vec3(0.2126, 0.7152, 0.0722));
}

float sdRoundedBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 logicalSize = max(uSize, vec2(1.0));
  vec2 halfSize = logicalSize * 0.5;
  float r = clamp(uRadius, 0.0, min(halfSize.x, halfSize.y));

  float receiverDist = sdRoundedBox(pos - halfSize, halfSize, r);
  float edgeDist = max(0.0, -receiverDist);
  float bevel = smoothstep(max(uBevelWidth, 1.0), 0.0, edgeDist);

  vec3 baseLinear = srgbToLinear(uBaseColor.rgb);
  float baseLuma = luminance(baseLinear);
  bool isDarkBase = baseLuma < 0.18;

  vec3 accumLight = vec3(0.0);
  float accumWeight = 0.0;
  float rimScale = clamp(uRimIntensity, 0.0, 1.5);
  float defaultReach = max(uFalloffRadius, 1.0);

  for (int i = 0; i < kMaxEmitters; i++) {
    if (float(i) >= uEmitterCount) {
      break;
    }

    vec4 rect = uEmitterRect[i];
    vec4 meta = uEmitterMeta[i];
    vec4 eSrgb = uEmitterColor[i];

    vec2 eCenter = rect.xy;
    vec2 eHalf = max(rect.zw, vec2(0.5));
    float eCorner = clamp(meta.x, 0.0, min(eHalf.x, eHalf.y));
    float reach = meta.y > 0.0 ? meta.y : defaultReach;
    float eIntensity = clamp(meta.z, 0.0, 2.0) * clamp(eSrgb.a, 0.0, 1.0);
    float mode = meta.w;

    if (eIntensity <= 0.0001) {
      continue;
    }

    vec3 eLinear = srgbToLinear(eSrgb.rgb);
    if (!isDarkBase) {
      // Near-black surfaces do not emit light onto a light surface.
      float maxChannel = max(eLinear.r, max(eLinear.g, eLinear.b));
      eIntensity *= smoothstep(0.012, 0.09, maxChannel);
      if (eIntensity <= 0.0001) {
        continue;
      }
    }

    float d = max(0.0, sdRoundedBox(pos - eCenter, eHalf, eCorner));
    float w = 0.0;

    if (mode < 0.5) {
      // Point / child / sibling / behind-card lantern:
      // Brightest at emitter edge, decaying smoothly to exact zero at reach.
      float t = clamp(1.0 - d / reach, 0.0, 1.0);
      float s = t * t * (3.0 - 2.0 * t);
      float radialWeight = pow(s, 1.35);
      float edgeBoost = 1.0 + bevel * rimScale * 0.95;
      w = radialWeight * edgeBoost;
    } else {
      // Enclosing surrounding container:
      // Outer perimeter and corners catch subtle surrounding color, fading inward.
      float outerContain = smoothstep(reach, 0.0, d);
      float inwardReach = clamp(max(uBevelWidth * 2.2, reach * 0.55), 8.0, min(halfSize.x, halfSize.y) * 0.78);
      float tIn = clamp(1.0 - edgeDist / inwardReach, 0.0, 1.0);
      float sIn = tIn * tIn * (3.0 - 2.0 * tIn);
      float perimeterWeight = pow(sIn, 1.65) * (0.42 + 0.78 * rimScale);
      w = outerContain * perimeterWeight;
    }

    float contrib = w * eIntensity;
    if (contrib > 0.0001) {
      accumLight += eLinear * contrib;
      accumWeight += contrib;
    }
  }

  vec3 compositedLinear = baseLinear;
  if (accumWeight > 0.0001) {
    float refl = clamp(uReflectivity, 0.0, 1.0);
    float coverage = 1.0 - exp(-accumWeight * 1.15);
    vec3 avgEmitterLinear = accumLight / accumWeight;

    if (isDarkBase) {
      // Dark surface: physical linear-light lift + tint from nearby lanterns.
      vec3 softLift = (accumLight / (1.0 + accumLight * 0.55)) * refl * 0.42;
      vec3 candidate = baseLinear + softLift;
      float outLuma = luminance(candidate);
      float maxLuma = min(baseLuma + 0.15, 0.18);
      if (outLuma > maxLuma && outLuma > baseLuma + 0.0001) {
        float scale = (maxLuma - baseLuma) / (outLuma - baseLuma);
        candidate = baseLinear + (candidate - baseLinear) * scale;
      }
      compositedLinear = candidate;
    } else {
      // Light surface: compensate for sRGB gamma compression near 1.0 so the
      // surrounding falloff radius and hue reflection match dark-mode visibility
      // while preserving crisp dark-text contrast.
      float lightCoverage = 1.0 - exp(-accumWeight * 1.85);
      float perceptualCoverage = pow(clamp(lightCoverage, 0.0, 1.0), 0.72);
      float maxE = max(avgEmitterLinear.r, max(avgEmitterLinear.g, avgEmitterLinear.b));
      vec3 radiantHue = maxE > 0.001 ? mix(avgEmitterLinear, avgEmitterLinear / maxE, 0.45) : avgEmitterLinear;

      float tintAmt = clamp(perceptualCoverage * refl * 0.72, 0.0, 0.68);
      vec3 candidate = mix(baseLinear, radiantHue, tintAmt);
      float outLuma = luminance(candidate);
      float minLuma = 0.48;
      if (outLuma < minLuma && baseLuma > outLuma + 0.0001) {
        float tClamp = clamp((minLuma - outLuma) / (baseLuma - outLuma), 0.0, 1.0);
        candidate = mix(candidate, baseLinear, tClamp);
      }
      compositedLinear = candidate;
    }
  }

  vec3 finalSrgb = clamp(linearToSrgb(compositedLinear), 0.0, 1.0);
  float alpha = uBaseColor.a;
  fragColor = vec4(finalSrgb * alpha, alpha);
}
