#pragma header

uniform float uScale;
uniform float uIntensity;
uniform float uTime;
uniform vec3 uRainColor;

float rainRandom(vec2 position) {
    return fract(sin(dot(mod(position, 1000.0), vec2(12.9898, 78.233))) * 43758.5453);
}

// Keep the original four-layer rain pattern in camera coordinates.
float streakDistance(vec2 position, float scale) {
    position *= 0.1;
    position.x += position.y * 0.1;
    position.y = (position.y - uTime * 500.0 / scale) * 0.03;
    float column = floor(position.x);
    position.y += mod(column, 2.0) * 0.5 + (rainRandom(vec2(column)) - 0.5) * 0.3;
    vec2 cell = floor(position);
    if (rainRandom(cell) < mix(1.0, 0.1, uIntensity)) return 1.0;
    vec2 offset = fract(position) + vec2((rainRandom(cell.yx) * 2.0 - 1.0) * 0.35, 0.0);
    vec2 sides = abs(offset - 0.5);
    return max(sides.x * 0.8, sides.y * 0.5) - 0.1;
}

void main() {
    vec2 uv = openfl_TextureCoordv;
    vec2 position = uv * openfl_TextureSize;
    float spacing = max(1.0, uScale);
    float glow = 0.0;
    float coverage = 0.0;

    for (int i = 0; i < 4; i++) {
        float scale = i == 3 ? 4.8 : 1.0 + float(i) * 0.8;
        float distance = streakDistance(position * scale / spacing + 500.0 * float(i), scale);
        if (distance < 0.0) {
            float strength = (1.0 - exp(distance * 5.0)) * 2.0 / scale;
            position += vec2(10.0, -2.0) * strength * spacing;
            coverage += (1.0 - coverage) * 0.75;
            glow += strength;
        }
    }

    vec2 padding = 0.5 / openfl_TextureSize;
    vec4 scene = flixel_texture2D(bitmap, clamp(position / openfl_TextureSize, padding, 1.0 - padding));
    scene.rgb += vec3(0.1, 0.15, 0.2) * glow * scene.a;
    scene.rgb = mix(scene.rgb, uRainColor * scene.a, 0.1 * coverage);
    gl_FragColor = scene;
}
