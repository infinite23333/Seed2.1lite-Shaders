#version 330 compatibility

/* const int colortex0Format = RGB16;  */
/* const int colortex1Format = RGBA8;  */
/* const int colortex2Format = RGB16;  */
/* const bool colortex1Clear = false;  */
/* const bool colortex2Clear = false;  */

#include "/lib/config.glsl"
#include "/lib/common.glsl"
#include "/lib/lighting.glsl"

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform vec3 skyColor;
uniform vec3 fogColor;

uniform float rainStrength;
uniform float wetness;
uniform float thunderStrength;
uniform float near;
uniform float far;

uniform int isEyeInWater;
uniform bool hasCeiling;
uniform bool hasSkylight;

in vec2 texcoord;
layout(location = 0) out vec4 color;

void main() {
    float depth = texture(depthtex0, texcoord).r;
    vec3 albedo = texture(colortex0, texcoord).rgb;

    // Sky pixels: keep the vanilla sky / sun / moon untouched.
    if (depth >= 0.99999) {
        color = vec4(albedo, 1.0);
        return;
    }

    vec4 md = texture(colortex1, texcoord);
    float blockLight = saturate(md.r);
    float skyLight   = saturate(md.g);
    float material   = md.b;
    float roughness  = md.a;
    vec3 normal      = decodeNormal(texture(colortex2, texcoord).rgb);

    vec3 viewPos  = viewPosFromDepth(texcoord, depth, gbufferProjectionInverse);
    vec3 playerPos = playerPosFromView(viewPos, gbufferModelViewInverse);
    vec3 worldPos  = playerPos + cameraPosition;
    vec3 worldViewDir = normalize(mat3(gbufferModelViewInverse) * viewPos);

    vec3 alb = srgbToLinear(max(albedo, 0.0));

    bool isNether = hasCeiling;

    // ---- light directions ----
    vec3 sunDir   = safeNormalize(mat3(gbufferModelViewInverse) * sunPosition);
    vec3 lightDir = getWorldLightDir(gbufferModelViewInverse, shadowLightPosition);
    float dayFactor = saturate(sunDir.y * 3.0 + 0.5);

    // ---- shadow factor (skipped in the Nether / underground) ----
    float shadow = 1.0;
    if (!isNether && skyLight > 0.01 && skyColor.y > 0.05) {
        vec3 shadowScreen = toShadowScreen(playerPos, shadowModelView, shadowProjection);
        shadow = getShadowFactor(shadowScreen);
    }

    // ---- direct sun / moon ----
    float ndl = max(dot(normal, lightDir), 0.0);
    vec3 directColor;
    float directIntensity;
    if (dayFactor > 0.5) {
        // Warm tint near the horizon (sunrise / sunset), white overhead.
        float horizonWarm = saturate(1.0 - sunDir.y * 2.2);
        directColor = mix(vec3(1.0, 0.96, 0.88), vec3(1.0, 0.72, 0.42), horizonWarm);
        directIntensity = SUN_INTENSITY * ndl * shadow * skyLight;
    } else {
        directColor = MOONLIGHT_COLOR;
        directIntensity = MOON_INTENSITY * ndl * shadow * skyLight;
    }
    vec3 direct = directColor * directIntensity;

    // ---- indirect sky ambient ----
    vec3 skyAmbient = mix(skyColor, vec3(0.22, 0.28, 0.40), 0.5) * SKYLIGHT_AMBIENT;
    vec3 ambientSky = skyAmbient * pow(skyLight, 1.5);

    // ---- blocklight (torches, lava, glowstone, ...) ----
    vec3 blockLightCol = BLOCKLIGHT_COLOR * pow(blockLight, 2.0) * BLOCKLIGHT_STRENGTH;

    // ---- ambient floor so caves and nights are never pitch black ----
    vec3 ambientFloor = vec3(CAVE_AMBIENT);
    ambientFloor += vec3(NIGHT_AMBIENT_FLOOR) * (1.0 - dayFactor);
    if (isEyeInWater == 1) ambientFloor += vec3(0.05, 0.07, 0.08);

    vec3 lightSum = direct + ambientSky + blockLightCol + ambientFloor;

    // Storm darkening
    lightSum *= 1.0 - thunderStrength * 0.25;

    vec3 lit = alb * lightSum;

    // Protect emissive blocks (lava, glowstone, torches) from being dimmed.
    float emissive = smoothstep(0.75, 1.0, blockLight);
    lit += alb * emissive * 0.85 * BLOCKLIGHT_COLOR;

    // ---- Blinn-Phong specular on glossy surfaces ----
    vec3 halfDir = safeNormalize(lightDir - worldViewDir);
    float specPow = mix(90.0, 8.0, roughness);
    float spec = pow(max(dot(normal, halfDir), 0.0), specPow);
    float specStrength = mix(1.0, 0.12, roughness);
    lit += directColor * spec * specStrength * shadow * skyLight;

    // Subtle ambient occlusion feel from face orientation in tight corners.
    float cavity = 0.75 + 0.25 * max(normal.y, 0.0);
    lit *= cavity;

    color = vec4(lit, 1.0);
}
