#version 150
#moj_import <fog.glsl>

uniform sampler2D Sampler0;

uniform vec4 ColorModulator;
uniform float FogStart;
uniform float FogEnd;
uniform vec4 FogColor;
uniform vec2 uvOffset;
uniform vec4 cloudColor;

// Farfield's distant terrain (FarfieldCompat): its depth, the matrix that reads it, its depth convention.
uniform sampler2D LodDepth;
uniform mat4 LodInverse;
uniform vec2 LodFlags;
uniform float LodActive;
uniform vec2 ScreenSize;

in vec2 texCoord0;
in float vertexDistance;
in vec4 vertexColor;
in vec3 viewPosition;

out vec4 fragColor;

// True where distant terrain stands in front of this fragment.
bool behindDistantTerrain() {
    vec2 uv = gl_FragCoord.xy / ScreenSize;
    float d = texture(LodDepth, uv).r;
    if(LodFlags.x > 0.5 ? d <= 0.0 : d >= 1.0) return false;

    float ndcDepth = LodFlags.y > 0.5 ? d : d * 2.0 - 1.0;
    vec4 terrain = LodInverse * vec4(uv * 2.0 - 1.0, ndcDepth, 1.0);
    return length(terrain.xyz / terrain.w) < length(viewPosition);
}

void main() {
    vec4 color = texture(Sampler0, texCoord0 + uvOffset) * cloudColor * ColorModulator;
    if(color.a < 0.01) discard;
    if(LodActive > 0.5 && behindDistantTerrain()) discard;
    float d = length(texCoord0) * 512;
    fragColor = linear_fog(color, d, 128, 512, FogColor);
}
