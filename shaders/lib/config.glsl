/*
    Aurora Shaders — tuning configuration
    All values below are compile-time constants. Adjust them to taste,
    then reload the shader pack (F3+R / Options -> Shaders -> Reload).
*/

#ifndef AURORA_CONFIG_GLSL
#define AURORA_CONFIG_GLSL

// ---------------- Shadow map ----------------
const int   SHADOW_RESOLUTION      = 2048;   // shadow map texel size (power of two)
const float SHADOW_DISTANCE        = 160.0;  // visible shadow distance in blocks
const float SHADOW_BIAS            = 0.0006; // self-shadowing bias
const float SHADOW_SOFTNESS         = 1.6;   // PCF penumbra radius in texels

// ---------------- Lighting ----------------
const float SUN_INTENSITY          = 1.35;
const float MOON_INTENSITY         = 0.32;
const float SKYLIGHT_AMBIENT       = 0.55;  // indirect sky ambient strength
const float BLOCKLIGHT_STRENGTH    = 1.15;
const float CAVE_AMBIENT           = 0.13;  // minimum ambient so caves are not pitch black
const float NIGHT_AMBIENT_FLOOR     = 0.10; // extra floor applied at night (never fully dark)
const vec3  BLOCKLIGHT_COLOR       = vec3(1.00, 0.52, 0.14);
const vec3  MOONLIGHT_COLOR         = vec3(0.45, 0.55, 0.85);

// ---------------- Volumetric clouds ----------------
const float CLOUD_COVERAGE          = 0.58;  // 0..1, higher = more cloud
const float CLOUD_DENSITY           = 0.85;
const float CLOUD_HEIGHT_LOW        = 110.0;
const float CLOUD_HEIGHT_HIGH      = 150.0;
const float CLOUD_SPEED             = 0.012;
const int   CLOUD_SAMPLES          = 14;     // raymarch samples (perf / quality)

// ---------------- Reflections (SSR) ----------------
const int   SSR_MAX_STEPS          = 16;
const float SSR_MAX_DISTANCE        = 48.0;  // blocks
const float SSR_STEP_SIZE          = 2.4;
const float SSR_FRESNEL_MIN        = 0.04;  // minimum reflection on glossy surfaces
const float WATER_REFLECTIVITY      = 0.85;

// ---------------- Rain puddles ----------------
const float PUDDLE_COVERAGE         = 0.45;   // fraction of ground that becomes puddles when raining
const float PUDDLE_ROUGHNESS        = 0.08;

// ---------------- Fog & atmosphere ----------------
const float FOG_DENSITY_OVERWORLD   = 0.0038;
const float FOG_DENSITY_NETHER      = 0.012;
const float WATER_FOG_DENSITY       = 0.010; // kept low so underwater view stays clear
const float UNDERWATER_CLARITY      = 1.35;  // contrast boost while submerged

// ---------------- Color grading ----------------
const float EXPOSURE                = 1.05;
const float SATURATION              = 1.08;
const float CONTRAST                = 1.06;
const float VIGNETTE_STRENGTH       = 0.22;

#endif // AURORA_CONFIG_GLSL
