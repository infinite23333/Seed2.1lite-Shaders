#version 330 compatibility

#include "/lib/config.glsl"
#include "/lib/common.glsl"
#include "/lib/fog.glsl"

uniform sampler2D colortex0;
uniform sampler2D depthtex0;

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;

uniform vec3 fogColor;
uniform vec3 skyColor;
uniform vec3 sunPosition;

uniform float rainStrength;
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
    vec3 sceneColor = texture(colortex0, texcoord).rgb;

    bool isNether = hasCeiling;
    bool isEnd = false; // End is covered by the world1 passthrough fallback

    vec3 viewPos = viewPosFromDepth(texcoord, depth, gbufferProjectionInverse);
    vec3 viewDir = normalize(mat3(gbufferModelViewInverse) * viewPos);

    // ---------------- Distance fog ----------------
    sceneColor = applyFog(sceneColor, depth, viewDir, isNether, isEnd,
                          isEyeInWater, fogColor, skyColor, rainStrength, near, far);

    // ---------------- Underwater clarity ----------------
    if (isEyeInWater == 1) {
        sceneColor = (sceneColor - 0.5) * UNDERWATER_CLARITY + 0.5;
        sceneColor = saturate(sceneColor);
    }

    // ---------------- Night lift: never let the scene go pitch black ----------------
    float luma = luminance(sceneColor);
    float nightFloor = NIGHT_AMBIENT_FLOOR * 0.6;
    if (luma < nightFloor) {
        sceneColor *= nightFloor / max(luma, 1e-4);
    }

    // Storm overall darkening, applied on top of fog.
    sceneColor *= 1.0 - thunderStrength * 0.2;

    color = vec4(sceneColor, 1.0);
}
