#version 330 compatibility

/* RENDERTARGETS: 0,1 */

uniform sampler2D gtexture;
uniform float alphaTestRef;

in vec2 texcoord;
in vec4 glcolor;

layout(location = 0) out vec4 albedo;
layout(location = 1) out vec4 matData;

void main() {
    vec4 c = texture(gtexture, texcoord) * glcolor;
    if (c.a < alphaTestRef) discard;

    albedo  = vec4(c.rgb, c.a);
    matData = vec4(1.0, 1.0, 0.0, 0.8);
}
