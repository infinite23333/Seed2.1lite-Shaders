/*
    Aurora Shaders — screen-space reflections, fresnel and rain puddle mask
*/

#ifndef AURORA_REFLECTIONS_GLSL
#define AURORA_REFLECTIONS_GLSL

#include "/lib/config.glsl"
#include "/lib/common.glsl"

// Puddle coverage on upward-facing solid ground, driven by smoothed wetness.
float puddleMask(vec2 worldXZ, float wetness) {
    float n = fbm2D(worldXZ * 0.35);
    float local = saturate((n - (1.0 - PUDDLE_COVERAGE)) * 2.0);
    return local * wetness;
}

// Fresnel term (Schlick approximation)
float fresnelTerm(vec3 normal, vec3 viewDir, float minReflectivity) {
    float ndv = max(dot(normal, -viewDir), 0.0);
    return minReflectivity + (1.0 - minReflectivity) * pow(1.0 - ndv, 5.0);
}

// Screen-space raymarch. Returns reflected radiance and blend weight.
// scene: lit color buffer (colortex0), depth: depthtex0.
vec3 traceSSR(vec3 worldPos, vec3 viewDir, vec3 normal, vec2 uv,
              float roughness, float reflectivity,
              sampler2D scene, sampler2D depthTex,
              mat4 gbufferModelView, mat4 gbufferModelViewInverse,
              mat4 gbufferProjection, mat4 gbufferProjectionInverse) {
    vec3 rayDir = reflect(normalize(-viewDir), normal);
    if (rayDir.y > -0.05 && normal.y < 0.5) rayDir.y = abs(rayDir.y);

    vec3 pos = worldPos;
    vec3 hitColor = vec3(0.0);
    float hitWeight = 0.0;

    float stepLen = SSR_STEP_SIZE * mix(1.0, 1.0 + roughness, 0.5);

    for (int i = 0; i < SSR_MAX_STEPS; i++) {
        pos += rayDir * stepLen;

        vec4 viewPos = gbufferModelView * vec4(pos, 1.0);
        vec4 clipPos = gbufferProjection * viewPos;
        vec2 suv = clipPos.xy / clipPos.w * 0.5 + 0.5;

        if (suv.x < 0.0 || suv.x > 1.0 || suv.y < 0.0 || suv.y > 1.0) break;

        float hitDepth = texture(depthTex, suv).r;
        if (hitDepth > 0.9999) break; // sky behind the ray

        vec3 hitView = viewPosFromDepth(suv, hitDepth, gbufferProjectionInverse);
        vec3 hitPlayer = playerPosFromView(hitView, gbufferModelViewInverse);
        float hitDist = distance(pos, hitPlayer);

        if (hitDist < 0.6) {
            // refine with a couple of smaller steps
            vec3 back = rayDir * stepLen * 0.5;
            for (int j = 0; j < 3; j++) {
                pos -= back;
                vec4 vp = gbufferModelView * vec4(pos, 1.0);
                vec4 cp = gbufferProjection * vp;
                vec2 u2 = cp.xy / cp.w * 0.5 + 0.5;
                if (u2.x < 0.0 || u2.x > 1.0 || u2.y < 0.0 || u2.y > 1.0) break;
                float d2 = texture(depthTex, u2).r;
                if (d2 > 0.9999) break;
                vec3 hv = viewPosFromDepth(u2, d2, gbufferProjectionInverse);
                vec3 hp = playerPosFromView(hv, gbufferModelViewInverse);
                if (distance(pos, hp) < 0.6) { suv = u2; hitDist = distance(pos, hp); }
                back *= 0.5;
            }
            hitColor = texture(scene, suv).rgb;
            float distFade = 1.0 - saturate(length(worldPos - hitPlayer) / SSR_MAX_DISTANCE);
            hitWeight = reflectivity * distFade;
            break;
        }
    }

    return hitColor * hitWeight;
}

#endif // AURORA_REFLECTIONS_GLSL
