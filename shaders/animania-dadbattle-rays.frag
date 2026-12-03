#pragma header

uniform float iTime;
uniform vec2 resolution;

float rayStrength(vec2 source, vec2 direction, vec2 pixel, vec2 seed, float speed) {
    vec2 path = pixel - source;
    float cosine = dot(normalize(path), direction);
    float energy = 0.75 + 0.15 * sin(cosine * seed.x + iTime * speed)
        + 0.20 * cos(-cosine * seed.y + iTime * speed);
    return clamp(energy, 0.0, 1.0) * clamp(1.0 - length(path) / resolution.x, 0.5, 1.0);
}

void main() {
    vec2 uv = openfl_TextureCoordv;
    vec2 pixel = vec2(uv.x, 1.0 - uv.y) * resolution;
    float first = rayStrength(vec2(0.2, 1.5) * resolution,
        normalize(vec2(1.0, -0.116)), pixel, vec2(36.2214, 21.11349), 1.5);
    float second = rayStrength(vec2(0.3, 1.6) * resolution,
        normalize(vec2(1.0, 0.241)), pixel, vec2(22.39910, 18.0234), 1.1);
    vec3 rays = (first * 0.5 + second * 0.4) * vec3(1.3, 1.2, 0.9);
    float alpha = flixel_texture2D(bitmap, uv).a;
    gl_FragColor = vec4(clamp(rays * 2.0 - 0.5, 0.0, 1.0) * alpha, alpha);
}
