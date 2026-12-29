#version 330 compatibility

/* RENDERTARGETS: 0,1,2 */

uniform sampler2D gtexture;
uniform float alphaTestRef;

in vec2 texcoord;
in vec2 lmcoord;
in vec4 glcolor;

layout(location = 0) out vec4 albedo;
layout(location = 1) out vec4 matData;
layout(location = 2) out vec4 normalOut;

void main() {
    vec4 c = texture(gtexture, texcoord) * glcolor;
    if (c.a < alphaTestRef) discard;

    albedo    = vec4(c.rgb, c.a);
    matData   = vec4(lmcoord.r, lmcoord.g, 2.0, 0.9);
    normalOut = vec4(0.5, 1.0, 0.5, 1.0);
}
