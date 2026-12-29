/*
    Aurora Shaders — procedural volumetric-style cloud layer
    2.5D FBM slab, front-to-back alpha accumulation.
*/

#ifndef AURORA_CLOUDS_GLSL
#define AURORA_CLOUDS_GLSL

#include "/lib/config.glsl"
#include "/lib/common.glsl"

float cloudDensity(vec3 p, float time, float rain) {
    vec2 cuv = p.xz * 0.006 + vec2(time * CLOUD_SPEED, time * CLOUD_SPEED * 0.55);
    float n = fbm2D(cuv);

    float thickness = remap(p.y, CLOUD_HEIGHT_LOW, CLOUD_HEIGHT_HIGH, 0.0, 1.0);
    float cover = CLOUD_COVERAGE + rain * 0.12;

    float d = saturate((n - cover) * 2.2) * CLOUD_DENSITY;
    d *= smoothstep(0.0, 0.30, thickness) * smoothstep(1.0, 0.55, thickness);
    return d;
}

// Returns rgb = cloud radiance, a = cloud opacity (0..1)
vec4 renderClouds(vec3 camWorldPos, vec3 viewDir, vec3 sunDir,
                  vec3 zenithColor, vec3 horizonColor, vec3 sunColor,
                  float dayFactor, float rain, float time) {
    if (viewDir.y < -0.02) return vec4(0.0);

    float h0 = CLOUD_HEIGHT_LOW;
    float h1 = CLOUD_HEIGHT_HIGH;

    float t0 = (h0 - camWorldPos.y) / viewDir.y;
    float t1 = (h1 - camWorldPos.y) / viewDir.y;
    float tNear = max(min(t0, t1), 0.0);
    float tFar  = max(t0, t1);
    if (tFar <= 0.0) return vec4(0.0);

    float stepLen = (tFar - tNear) / float(CLOUD_SAMPLES);
    float transmittance = 1.0;
    vec3 radiance = vec3(0.0);

    vec3 cloudAmbient = mix(zenithColor * 0.45, horizonColor, 0.55);
    float sunUp = max(sunDir.y, 0.0);

    for (int i = 0; i < CLOUD_SAMPLES; i++) {
        float t = tNear + (float(i) + 0.5) * stepLen;
        vec3 p = camWorldPos + viewDir * t;

        float d = cloudDensity(p, time, rain);
        if (d > 0.003) {
            float thickness = remap(p.y, h0, h1, 0.0, 1.0);
            vec3 sunLit = sunColor * (0.30 + 0.70 * sunUp);
            vec3 col = mix(cloudAmbient, sunLit, 0.72);
            // Undersides are darker; tops catch the light.
            col *= mix(0.50, 1.0, thickness);
            // Storm clouds darken overall.
            col *= 1.0 - rain * 0.35;
            // Night clouds stay faintly moonlit.
            col *= mix(0.35, 1.0, dayFactor);

            radiance += transmittance * d * col;
            transmittance *= (1.0 - d);
            if (transmittance < 0.03) break;
        }
    }

    return vec4(radiance, 1.0 - transmittance);
}

#endif // AURORA_CLOUDS_GLSL
