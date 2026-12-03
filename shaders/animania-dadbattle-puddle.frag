#pragma header

uniform float iTime;

void main() {
    vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);
    vec3 axis = vec3(0.5773503);
    const float hue = -0.4537856;
    vec3 darkened = color.rgb * cos(hue)
        + cross(axis, color.rgb) * sin(hue)
        + axis * dot(axis, color.rgb) * (1.0 - cos(hue));
    float ripples = sin(gl_FragCoord.y * 0.16 + iTime * 6.0 + sin(gl_FragCoord.x * 0.031));
    gl_FragColor = vec4(max(darkened, vec3(0.0)) * (0.45 + ripples * 0.08), color.a);
}
