/*
    Aurora Shaders — distance fog, underwater clarity and dimension fog
*/

#ifndef AURORA_FOG_GLSL
#define AURORA_FOG_GLSL

#include "/lib/config.glsl"
#include "/lib/common.glsl"

vec3 applyFog(vec3 color, float depth, vec3 viewDir,
              bool isNether, bool isEnd, int eyeInWater,
              vec3 fogColor, vec3 skyColor, float rain,
              float nearPlane, float farPlane) {
    float dist = linearDepth(depth, nearPlane, farPlane);

    float density;
    if (eyeInWater == 1) {
        density = WATER_FOG_DENSITY;            // kept low: clear underwater view
    } else if (isNether) {
        density = FOG_DENSITY_NETHER;
    } else {
        density = FOG_DENSITY_OVERWORLD * (1.0 + rain * 0.55);
    }

    float fogF = 1.0 - exp(-dist * density);
    fogF = saturate(fogF);

    vec3 fogC = fogColor;
    if (!isNether) {
        float horizon = saturate(viewDir.y * 0.5 + 0.5);
        fogC = mix(fogColor, skyColor, horizon * 0.55);
    }

    if (eyeInWater == 1) {
        // Gentle clear teal tint instead of heavy vanilla blue
        fogC = mix(fogC, vec3(0.30, 0.50, 0.56), 0.55);
    }
    if (isEnd) {
        fogC = mix(fogC, vec3(0.10, 0.07, 0.13), 0.4);
    }

    return mix(color, fogC, fogF);
}

#endif // AURORA_FOG_GLSL
