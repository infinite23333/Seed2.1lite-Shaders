#version 330 compatibility

/* RENDERTARGETS: 0,1,2 */

uniform sampler2D gtexture;
uniform float alphaTestRef;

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

    albedo    = vec4(c.rgb, c.a);
    // material 2 = other translucent (glass / leaves / ice)
    matData   = vec4(lmcoord.r, lmcoord.g, 2.0, 0.45);
    normalOut = vec4(normal * 0.5 + 0.5, 1.0);
}
