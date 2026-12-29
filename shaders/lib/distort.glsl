/*
    Aurora Shaders — shadow map distortion and shadow constants
*/

#ifndef AURORA_DISTORT_GLSL
#define AURORA_DISTORT_GLSL

#include "/lib/config.glsl"

const int   shadowMapResolution    = SHADOW_RESOLUTION;
const float shadowDistanceRenderMul = 1.0;

const bool shadowtex0Nearest = true;
const bool shadowtex1Nearest = true;
const bool shadowcolor0Nearest = true;

// Packs nearby geometry into the centre of the shadow map so close shadows
// keep most of the texel resolution.
vec3 distortShadowClipPos(vec3 shadowClipPos) {
    float distortionFactor = length(shadowClipPos.xy);
    distortionFactor += 0.1;
    shadowClipPos.xy /= distortionFactor;
    shadowClipPos.z *= 0.5;
    return shadowClipPos;
}

#endif // AURORA_DISTORT_GLSL
