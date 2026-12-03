#version 460 core
precision mediump float;

#include <flutter/runtime_effect.glsl>

// Uniform layout (12 floats total):
//  [0..1]  uSize    - logical canvas size in pixels
//  [2]     uTime    - monotonic animation time in seconds
//  [3..5]  uAccent  - normalized RGB theme accent color
//  [6]     uDark    - 0.0 for light mode, 1.0 for dark mode
//  [7..8]  uPointer - normalized (0..1) touch / scroll parallax offset
//  [9..11] uCardBg  - normalized RGB base card surface color
uniform vec2 uSize;
uniform float uTime;
uniform vec3 uAccent;
uniform float uDark;
uniform vec2 uPointer;
uniform vec3 uCardBg;

out vec4 fragColor;

float hash21(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void main() {
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / safeSize;
  float aspect = safeSize.x / safeSize.y;

  // Aspect-normalized coordinates centered in the hero surface.
  vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);
  vec2 drift = (uPointer - vec2(0.5)) * 0.24;

  // Smooth organic tempo (~7-9s cycle, visibly flowing within 1-2s).
  float t = uTime * 0.80;

  // 2-layer domain-warped fluid drapery field (5 cheap noise taps, <0.9ms GPU).
  vec2 w1 = vec2(
    valueNoise(p * 1.45 + vec2(t * 0.38, -t * 0.24) + drift * 0.50),
    valueNoise(p * 1.45 + vec2(-t * 0.28, t * 0.34) + vec2(3.7, 1.9) - drift * 0.40)
  );
  vec2 w2 = vec2(
    valueNoise(p * 2.25 + w1 * 1.55 + vec2(-t * 0.22, t * 0.26) + vec2(5.2, 1.3)),
    valueNoise(p * 2.25 - w1 * 1.35 + vec2(t * 0.26, -t * 0.18) + vec2(1.8, 6.4))
  );
  float flow = valueNoise(p * 1.90 + w2 * 1.35 + drift + vec2(t * 0.24, -t * 0.16));

  // Sculpted liquid-satin wave folds & curved silk drapery ridges.
  float theta = p.x * 2.05 - p.y * 1.35 + w1.x * 2.55 + w2.y * 1.75 - t * 0.92;
  float broadDrape = 0.5 + 0.5 * sin(theta * 2.25);
  float primaryFold = pow(1.0 - abs(sin(theta * 3.15 + w2.x * 2.10)), 2.65);
  float fineRipple = pow(1.0 - abs(sin(theta * 6.10 - w1.y * 2.85 + t * 0.42)), 3.50);
  float silkRidge = clamp(primaryFold * 0.72 + fineRipple * 0.38, 0.0, 1.0);
  float satinCrest = pow(primaryFold, 2.2) * smoothstep(0.18, 0.92, flow);

  // Three smoothly orbiting aurora light blooms illuminating the silk folds.
  vec2 orb1 = vec2(0.76 + 0.17 * sin(t * 0.80), 0.26 + 0.22 * cos(t * 0.64)) - drift * 0.14;
  vec2 orb2 = vec2(0.42 + 0.30 * cos(t * 0.58 + 1.15), 0.74 + 0.22 * sin(t * 0.74 + 0.45)) + drift * 0.12;
  vec2 orb3 = vec2(0.18 + 0.20 * sin(t * 0.52 + 2.40), 0.24 + 0.20 * cos(t * 0.70 + 1.65));

  vec2 d1 = (uv - orb1) * vec2(1.36, 1.70);
  vec2 d2 = (uv - orb2) * vec2(1.26, 1.64);
  vec2 d3 = (uv - orb3) * vec2(1.48, 1.85);
  float g1 = exp(-dot(d1, d1) * 2.20);
  float g2 = exp(-dot(d2, d2) * 2.40);
  float g3 = exp(-dot(d3, d3) * 2.75);
  float auroraField = clamp(g1 * 0.78 + g2 * 0.64 + g3 * 0.40, 0.0, 1.15);

  // Harmonized companion tints respecting all 7 presets + low-sat Zinc/Slate + custom HSV.
  float cMax = max(uAccent.r, max(uAccent.g, uAccent.b));
  float cMin = min(uAccent.r, min(uAccent.g, uAccent.b));
  float sat = clamp(cMax - cMin, 0.0, 1.0);

  vec3 companionCool = vec3(
    uAccent.r * 0.52 + uAccent.b * 0.48,
    uAccent.g * 0.70 + uAccent.b * 0.30,
    uAccent.b * 0.72 + uAccent.g * 0.28
  );
  vec3 companionWarm = vec3(
    uAccent.r * 0.74 + uAccent.g * 0.26,
    uAccent.g * 0.68 + uAccent.r * 0.32,
    uAccent.b * 0.64 + uAccent.r * 0.36
  );

  vec3 orbColor = mix(
    uAccent,
    companionCool,
    clamp(g2 / (g1 + g2 + 0.001), 0.0, 1.0) * (0.45 + sat * 0.45)
  );
  orbColor = mix(orbColor, companionWarm, clamp(g3 * 0.52, 0.0, 0.42));

  // Gentle legibility cushion behind the primary left balance digits & stats.
  vec2 textZone = (uv - vec2(0.28, 0.48)) * vec2(1.52, 2.05);
  float textProtect = exp(-dot(textZone, textZone) * 2.35);

  // Light mode: airy luminous pearl-aurora silk with delicate flowing satin contours (no top white bar).
  vec3 lightSilk = mix(orbColor, vec3(1.0), 0.16);
  vec3 lightCrestColor = mix(companionCool, vec3(1.0), 0.36);
  float lightBaseEnergy =
    g1 * (0.21 + 0.08 * broadDrape) +
    g2 * (0.17 + 0.07 * flow) +
    g3 * 0.10 +
    silkRidge * (0.065 + 0.060 * auroraField);
  float lightMask = clamp(lightBaseEnergy * mix(1.0, 0.52, textProtect), 0.0, 0.37);
  vec3 lightCol = mix(uCardBg, lightSilk, lightMask);
  // Subtle pearlescent contour highlight along silk wave crests (never clamping top edge to white).
  lightCol = mix(
    lightCol,
    lightCrestColor,
    clamp(satinCrest * (0.06 + 0.09 * auroraField) * mix(1.0, 0.45, textProtect), 0.0, 0.14)
  );

  // Dark mode: deep obsidian velvet sculpted with crisp flowing liquid-silk wave folds.
  vec3 darkMidTint = mix(
    orbColor,
    vec3(0.76, 0.86, 0.96),
    mix(0.32, 0.14, clamp(sat * 1.4, 0.0, 1.0))
  );
  vec3 darkSpecularTint = mix(
    companionCool,
    vec3(0.88, 0.95, 1.0),
    mix(0.46, 0.28, clamp(sat * 1.3, 0.0, 1.0))
  );

  // Deepen obsidian troughs slightly so sculpted silk wave relief reads clearly.
  vec3 obsidianBase = mix(uCardBg * 0.78, uCardBg, 0.45 + 0.55 * broadDrape);
  float foldRelief = silkRidge * (0.22 + 0.30 * auroraField) + broadDrape * (0.08 + 0.14 * auroraField);
  float darkBodyMask = clamp(foldRelief * mix(1.0, 0.50, textProtect), 0.0, 0.52);
  vec3 darkCol = mix(obsidianBase, darkMidTint, darkBodyMask);

  // Iridescent satin highlight glinting along the sharpest curved silk crests.
  float crestGlow = (satinCrest * 0.24 + fineRipple * 0.11 * (0.35 + 0.65 * auroraField))
      * mix(1.0, 0.42, textProtect);
  darkCol = mix(darkCol, darkSpecularTint, clamp(crestGlow, 0.0, 0.32));

  vec3 finalCol = clamp(mix(lightCol, darkCol, uDark), 0.0, 1.0);
  fragColor = vec4(finalCol, 1.0);
}
