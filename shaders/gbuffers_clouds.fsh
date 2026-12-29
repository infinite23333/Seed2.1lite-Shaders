#version 330 compatibility

// Vanilla flat cloud layer is hidden; the procedural volumetric cloud pass
// in composite2 replaces it.
layout(location = 0) out vec4 color;

void main() {
    discard;
}
