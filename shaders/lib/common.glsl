/*
    Aurora Shaders — shared math, noise, color-space and reconstruction helpers
*/

#ifndef AURORA_COMMON_GLSL
#define AURORA_COMMON_GLSL

// ---------- deterministic hash / noise ----------

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
    float n = hash21(p);
    return vec2(n, hash21(p + n));
}

float valueNoise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));

    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Fractal Brownian motion, 4 octaves
float fbm2D(vec2 p) {
    float sum = 0.0;
    float amp = 0.5;
    mat2 rot = mat2(0.8, 0.6, -0.6, 0.8);
    for (int i = 0; i < 4; i++) {
        sum += amp * valueNoise2D(p);
        p = rot * p * 2.03;
        amp *= 0.5;
    }
    return sum;
}

// ---------- color space ----------

vec3 srgbToLinear(vec3 c) { return pow(max(c, 0.0), vec3(2.2)); }
vec3 linearToSrgb(vec3 c) { return pow(max(c, 0.0), vec3(1.0 / 2.2)); }

float luminance(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

// ACES filmic tonemapping (Narkowicz fit)
vec3 acesTonemap(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

// ---------- geometry reconstruction ----------

vec3 viewPosFromDepth(vec2 uv, float depth, mat4 gbufferProjectionInverse) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 view = gbufferProjectionInverse * ndc;
    return view.xyz / view.w;
}

vec3 playerPosFromView(vec3 viewPos, mat4 gbufferModelViewInverse) {
    return (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
}

float linearDepth(float depth, float nearPlane, float farPlane) {
    float z = depth * 2.0 - 1.0;
    return (2.0 * nearPlane * farPlane) / (farPlane + nearPlane - z * (farPlane - nearPlane));
}

// ---------- normal encode / decode ----------

vec3 encodeNormal(vec3 n) { return n * 0.5 + 0.5; }
vec3 decodeNormal(vec3 e)  { return normalize(e * 2.0 - 1.0); }

// ---------- small utilities ----------

float saturate(float x) { return clamp(x, 0.0, 1.0); }
vec3  saturate(vec3 x)  { return clamp(x, 0.0, 1.0); }

// Normalize that falls back to up instead of producing NaN on a zero vector
// (e.g. missing sun/moon direction in the End or Nether).
vec3 safeNormalize(vec3 v) {
    float l = length(v);
    return l > 1e-5 ? v / l : vec3(0.0, 1.0, 0.0);
}

float remap(float x, float a, float b, float c, float d) {
    return c + (d - c) * saturate((x - a) / (b - a));
}

#endif // AURORA_COMMON_GLSL
