#version 330 compatibility

/* RENDERTARGETS: 0,1,2 */

#include "/lib/common.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform float frameTimeCounter;

in vec2 texcoord;
in vec2 lmcoord;
in vec4 glcolor;
in vec3 normal;

layout(location = 0) out vec4 albedo;
layout(location = 1) out vec4 matData;
layout(location = 2) out vec4 normalOut;

void main() {
    vec4 c = texture(gtexture, texcoord) * glcolor;
    if (c.a < alphaTestRef) discard;

    // Tiny animated sheen so the water surface feels alive without
    // distorting geometry or normals.
    float wave = fbm2D(texcoord * 24.0 + frameTimeCounter * 0.05);
    vec3 waterNormal = normalize(normal + vec3(wave - 0.5, 0.0, wave - 0.5) * 0.08);

    albedo    = vec4(c.rgb, c.a);
    // material 1 = water, glossy roughness
    matData   = vec4(lmcoord.r, lmcoord.g, 1.0, 0.06);
    normalOut = vec4(waterNormal * 0.5 + 0.5, 1.0);
}
