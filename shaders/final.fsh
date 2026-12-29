#version 330 compatibility

#include "/lib/config.glsl"
#include "/lib/common.glsl"

uniform sampler2D colortex0;
uniform float frameTimeCounter;

in vec2 texcoord;
layout(location = 0) out vec4 fragColor;

void main() {
    vec3 color = texture(colortex0, texcoord).rgb;

    // Exposure
    color *= EXPOSURE;

    // Contrast around mid-grey
    color = (color - 0.5) * CONTRAST + 0.5;

    // Saturation
    float luma = luminance(color);
    color = mix(vec3(luma), color, SATURATION);

    // Filmic tonemap
    color = acesTonemap(max(color, 0.0));

    // Back to sRGB
    color = linearToSrgb(color);

    // Vignette
    vec2 uv = texcoord - 0.5;
    float vignette = 1.0 - VIGNETTE_STRENGTH * dot(uv, uv) * 2.0;
    color *= saturate(vignette);

    // Subtle dithering to prevent banding
    float dither = hash21(texcoord * vec2(1920.0, 1080.0) + fract(frameTimeCounter)) / 255.0;
    color += dither;

    fragColor = vec4(saturate(color), 1.0);
}
