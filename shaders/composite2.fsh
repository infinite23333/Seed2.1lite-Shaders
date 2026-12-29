#version 330 compatibility

#include "/lib/config.glsl"
#include "/lib/common.glsl"
#include "/lib/clouds.glsl"
#include "/lib/reflections.glsl"

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 skyColor;
uniform vec3 fogColor;

uniform float wetness;
uniform float rainStrength;
uniform float frameTimeCounter;

uniform int isEyeInWater;
uniform bool hasCeiling;
uniform bool hasSkylight;

in vec2 texcoord;
layout(location = 0) out vec4 color;

void main() {
    float depth = texture(depthtex0, texcoord).r;
    vec3 sceneColor = texture(colortex0, texcoord).rgb;

    bool isNether = hasCeiling;
    vec3 sunDir = safeNormalize(mat3(gbufferModelViewInverse) * sunPosition);
    float dayFactor = saturate(sunDir.y * 3.0 + 0.5);

    // ---------------- Sky: procedural volumetric clouds ----------------
    if (depth >= 0.99999) {
        bool cloudsEnabled = !isNether && hasSkylight && skyColor.y > 0.08;
        if (cloudsEnabled) {
            vec4 ndc = vec4(texcoord * 2.0 - 1.0, 1.0, 1.0);
            vec4 view = gbufferProjectionInverse * ndc;
            vec3 viewDir = normalize(mat3(gbufferModelViewInverse) * (view.xyz / view.w));
            vec3 sunColor = mix(vec3(1.0, 0.95, 0.85), MOONLIGHT_COLOR, 1.0 - dayFactor);
            vec4 clouds = renderClouds(cameraPosition, viewDir, sunDir,
                                       skyColor, fogColor, sunColor,
                                       dayFactor, rainStrength, frameTimeCounter);
            sceneColor = mix(sceneColor, clouds.rgb, clouds.a);
        }
        color = vec4(sceneColor, 1.0);
        return;
    }

    // ---------------- Reconstruct surface data ----------------
    vec4 md = texture(colortex1, texcoord);
    float blockLight = saturate(md.r);
    float skyLight   = saturate(md.g);
    float material   = md.b;
    float roughness  = md.a;
    vec3 normal      = decodeNormal(texture(colortex2, texcoord).rgb);

    vec3 viewPos   = viewPosFromDepth(texcoord, depth, gbufferProjectionInverse);
    vec3 playerPos = playerPosFromView(viewPos, gbufferModelViewInverse);
    vec3 worldPos  = playerPos + cameraPosition;
    vec3 worldViewDir = normalize(mat3(gbufferModelViewInverse) * viewPos);

    // ---------------- Rain puddles on upward-facing ground ----------------
    float puddle = 0.0;
    if (material == 0.0 && normal.y > 0.6) {
        puddle = puddleMask(worldPos.xz, wetness);
    }
    // Wet ground darkens slightly and loses roughness.
    sceneColor *= 1.0 - puddle * 0.18;
    float wetRoughness = mix(roughness, PUDDLE_ROUGHNESS, puddle);

    // ---------------- Screen-space reflections ----------------
    if (!isNether) {
        float reflectivity;
        if (material == 1.0) {
            reflectivity = WATER_REFLECTIVITY;            // water
        } else if (material == 2.0) {
            reflectivity = 0.35;                          // glass / ice
        } else {
            reflectivity = 0.0;
        }
        reflectivity = mix(reflectivity, 1.0, puddle);

        if (reflectivity > 0.01) {
            vec3 reflection = traceSSR(worldPos, worldViewDir, normal, texcoord,
                                       wetRoughness, reflectivity,
                                       colortex0, depthtex0,
                                       gbufferModelView, gbufferModelViewInverse,
                                       gbufferProjection, gbufferProjectionInverse);
            float fr = fresnelTerm(normal, worldViewDir, SSR_FRESNEL_MIN);
            sceneColor += reflection * fr * reflectivity;
        }
    }

    color = vec4(sceneColor, 1.0);
}
