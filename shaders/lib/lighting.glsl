/*
    Aurora Shaders — shadow mapping and direct light helpers
*/

#ifndef AURORA_LIGHTING_GLSL
#define AURORA_LIGHTING_GLSL

#include "/lib/config.glsl"
#include "/lib/common.glsl"
#include "/lib/distort.glsl"

uniform sampler2D shadowtex0;
uniform sampler2D shadowtex1;
uniform sampler2D shadowcolor0;

// Transform a player-space position into shadow screen space (0..1)
vec3 toShadowScreen(vec3 playerPos, mat4 shadowModelView, mat4 shadowProjection) {
    vec4 shadowViewPos = shadowModelView * vec4(playerPos, 1.0);
    vec4 shadowClipPos = shadowProjection * shadowViewPos;
    shadowClipPos.z -= SHADOW_BIAS;
    shadowClipPos.xyz = distortShadowClipPos(shadowClipPos.xyz);
    vec3 shadowNdc = shadowClipPos.xyz / shadowClipPos.w;
    return shadowNdc * 0.5 + 0.5;
}

// PCF 3x3 shadow lookup. Returns sunlight transmission in 0..1 (RGB-aware
// transparent shadows are supported through shadowcolor0).
float getShadowFactor(vec3 shadowScreenPos) {
    if (shadowScreenPos.x < 0.0 || shadowScreenPos.x > 1.0 ||
        shadowScreenPos.y < 0.0 || shadowScreenPos.y > 1.0 ||
        shadowScreenPos.z > 1.0) {
        return 1.0;
    }

    float texel = SHADOW_SOFTNESS / float(shadowMapResolution);
    float total = 0.0;
    int taps = 0;

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            vec2 uv = shadowScreenPos.xy + vec2(x, y) * texel;
            float distAll   = texture(shadowtex0, uv).r;
            float distOpaque = texture(shadowtex1, uv).r;

            float transmission = 1.0;
            if (shadowScreenPos.z > distAll) {
                if (shadowScreenPos.z > distOpaque) {
                    transmission = 0.0;
                } else {
                    vec4 caster = texture(shadowcolor0, uv);
                    transmission = luminance(caster.rgb) * (1.0 - caster.a);
                }
            }
            total += transmission;
            taps++;
        }
    }
    return total / float(taps);
}

// World-space direction towards the active shadow light (sun or moon)
vec3 getWorldLightDir(mat4 gbufferModelViewInverse, vec3 shadowLightPosition) {
    return mat3(gbufferModelViewInverse) * safeNormalize(shadowLightPosition);
}

#endif // AURORA_LIGHTING_GLSL
