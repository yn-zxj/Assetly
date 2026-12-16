#version 460 core
precision highp float;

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

void main() {
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / safeSize;
  float aspect = safeSize.x / safeSize.y;

  // Aspect-normalized coordinates centered in the hero card.
  vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);
  vec2 drift = (uPointer - vec2(0.5)) * 0.28;

  // Lively, visibly flowing liquid tempo (~5-6s continuous organic cycle).
  float t = uTime * 1.18;

  // 3-stage incompressible curl-like fluid advection (pure C-infinity trig:
  // zero fp16 hash collapse, zero grid seams, zero straight diagonal stripes).
  vec2 z = p * 1.55 + drift * 0.65;
  z += 0.44 * vec2(sin(z.y * 1.85 + t * 0.95), cos(z.x * 1.75 - t * 0.82));
  z += 0.36 * vec2(cos(z.y * 2.45 - t * 0.84 + 1.4), sin(z.x * 2.30 + t * 0.96 + 0.8));
  z += 0.24 * vec2(sin((z.x + z.y) * 2.15 + t * 0.72), cos((z.x - z.y) * 2.05 - t * 0.78));

  // Interlocking curved liquid-silk currents & glowing fluid filaments.
  float wA = 0.5 + 0.5 * sin(z.x * 2.30 + z.y * 1.15 - t * 0.90);
  float wB = 0.5 + 0.5 * cos(z.y * 2.15 - z.x * 1.30 + t * 0.76);
  float silkFlow = smoothstep(0.14, 0.94, wA * 0.56 + wB * 0.44);
  float silkCurrent = pow(smoothstep(0.24, 0.96, wA * wB * 1.75), 1.55);
  float liquidRibbon = pow(smoothstep(0.45, 0.98, 1.0 - abs(wA - wB)), 2.10);

  // Domain-warped UV for morphing luminous aurora pools.
  vec2 wuv = uv + (z - p * 1.55) * 0.095;

  vec2 orb1 = vec2(0.76 + 0.16 * sin(t * 0.62), 0.26 + 0.18 * cos(t * 0.50)) - drift * 0.14;
  vec2 orb2 = vec2(0.44 + 0.26 * cos(t * 0.48 + 1.3), 0.74 + 0.20 * sin(t * 0.58 + 0.5)) + drift * 0.12;
  vec2 orb3 = vec2(0.18 + 0.18 * sin(t * 0.44 + 2.5), 0.24 + 0.18 * cos(t * 0.54 + 1.7));

  vec2 d1 = (wuv - orb1) * vec2(1.15, 1.38);
  vec2 d2 = (wuv - orb2) * vec2(1.08, 1.32);
  vec2 d3 = (wuv - orb3) * vec2(1.28, 1.52);
  float g1 = exp(-dot(d1, d1) * 1.85);
  float g2 = exp(-dot(d2, d2) * 1.95);
  float g3 = exp(-dot(d3, d3) * 2.15);
  float auroraField = clamp(g1 * 0.80 + g2 * 0.68 + g3 * 0.42, 0.0, 1.25);

  // Seamless perimeter feathering: fluid melts smoothly into uCardBg along all 4 edges
  // so the hero never looks hard-cut or pasted into the superellipse frame.
  vec2 edgeDist = min(uv, 1.0 - uv);
  float edgeX = smoothstep(0.0, 0.12, edgeDist.x);
  float edgeY = smoothstep(0.0, 0.16, edgeDist.y);
  float edgeSoft = mix(0.20, 1.0, edgeX * edgeY);

  // Harmonized companion tints respecting all 8 presets + Zinc/Slate + custom HSV.
  float cMax = max(uAccent.r, max(uAccent.g, uAccent.b));
  float cMin = min(uAccent.r, min(uAccent.g, uAccent.b));
  float sat = clamp(cMax - cMin, 0.0, 1.0);

  vec3 companionCool = vec3(
    uAccent.r * 0.46 + uAccent.b * 0.54,
    uAccent.g * 0.74 + uAccent.b * 0.26,
    uAccent.b * 0.76 + uAccent.g * 0.24
  );
  vec3 companionWarm = vec3(
    uAccent.r * 0.74 + uAccent.g * 0.26,
    uAccent.g * 0.68 + uAccent.r * 0.32,
    uAccent.b * 0.60 + uAccent.r * 0.40
  );

  vec3 poolColor = mix(
    uAccent,
    companionCool,
    clamp(g2 / (g1 + g2 + 0.001), 0.0, 1.0) * (0.45 + sat * 0.45)
  );
  poolColor = mix(poolColor, companionWarm, clamp(g3 * 0.50, 0.0, 0.40));

  // Wide, ultra-gentle readability cushion behind the left balance figures (zero visible edge).
  vec2 textZone = (uv - vec2(0.28, 0.46)) * vec2(1.05, 1.35);
  float textProtect = exp(-dot(textZone, textZone) * 1.45);

  // Subtle top-left glass sheen uniting interior fluid with the superellipse frame.
  float topSheen = smoothstep(0.58, 0.0, uv.y) * smoothstep(0.95, 0.10, uv.x);

  // Light mode: luminous pearl-silk fluid with clear, gracefully swirling tinted ribbons.
  vec3 lightSilk = mix(poolColor, vec3(1.0), 0.15);
  vec3 lightHighlight = mix(companionCool, vec3(1.0), 0.32);
  float lightEnergy =
    g1 * (0.20 + 0.14 * silkFlow) +
    g2 * (0.16 + 0.12 * wB) +
    g3 * 0.10 +
    silkCurrent * (0.14 + 0.10 * auroraField) +
    liquidRibbon * (0.09 + 0.08 * auroraField);
  float lightMask = clamp(lightEnergy * edgeSoft * mix(1.0, 0.62, textProtect), 0.0, 0.42);
  vec3 lightCol = mix(uCardBg, lightSilk, lightMask);
  lightCol = mix(
    lightCol,
    lightHighlight,
    clamp((silkCurrent * 0.12 + liquidRibbon * 0.10) * edgeSoft * mix(1.0, 0.55, textProtect), 0.0, 0.18)
  );
  lightCol = mix(lightCol, vec3(1.0), topSheen * 0.05);

  // Dark mode: deep obsidian velvet sculpted with vividly flowing, curved liquid-silk currents.
  vec3 darkMidTint = mix(
    poolColor,
    vec3(0.72, 0.88, 0.96),
    mix(0.32, 0.16, clamp(sat * 1.4, 0.0, 1.0))
  );
  vec3 darkLusterTint = mix(
    companionCool,
    vec3(0.86, 0.97, 1.0),
    mix(0.45, 0.28, clamp(sat * 1.3, 0.0, 1.0))
  );

  // Deepen obsidian troughs smoothly inside the card while keeping perimeter fused to uCardBg.
  vec3 darkBase = mix(uCardBg, uCardBg * 0.62, (0.35 + 0.65 * (1.0 - silkFlow)) * edgeSoft);
  float darkEnergy =
    g1 * (0.28 + 0.22 * silkFlow) +
    g2 * (0.22 + 0.18 * wB) +
    g3 * 0.12 +
    silkCurrent * (0.24 + 0.20 * auroraField) +
    liquidRibbon * (0.18 + 0.16 * auroraField);
  float darkBodyMask = clamp(darkEnergy * edgeSoft * mix(1.0, 0.60, textProtect), 0.0, 0.58);
  vec3 darkCol = mix(darkBase, darkMidTint, darkBodyMask);

  // Luminous iridescent crests gliding smoothly along the swirling silk filaments.
  float darkGlow = (silkCurrent * 0.20 + liquidRibbon * 0.22)
      * (0.45 + 0.55 * auroraField) * edgeSoft * mix(1.0, 0.52, textProtect);
  darkCol = mix(darkCol, darkLusterTint, clamp(darkGlow, 0.0, 0.34));
  darkCol = mix(darkCol, darkLusterTint, topSheen * 0.03);

  vec3 finalCol = clamp(mix(lightCol, darkCol, uDark), 0.0, 1.0);
  fragColor = vec4(finalCol, 1.0);
}
