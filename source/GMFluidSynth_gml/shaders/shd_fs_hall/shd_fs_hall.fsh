// The dark hall behind the notes: soft lights far away, two beams, and thin lines above every C
precision highp float;
varying vec2 v_uv;          // in the piano's units: x from its middle, height above the keys
uniform vec4 u_now;         // seconds, how loud the music is (0 to 1), -, -
uniform vec3 u_mood;        // the colour of the piece
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void main() {
    vec2 p = v_uv;
    vec3 c = mix(vec3(0.010, 0.012, 0.030), u_mood * 0.018, smoothstep(26.0, 0.0, p.y));
    c += u_mood * 0.055 * exp(-dot(p * vec2(0.035, 0.11), p * vec2(0.035, 0.11))) * (0.7 + 0.9 * u_now.y);
    for (int k = 0; k < 3; k++) {
        float f = float(k);
        float s = 7.5 + 4.0 * f;
        vec2 q = p / s + vec2(u_now.x * 0.006 * (f + 1.0), u_now.x * 0.004 * (f - 1.0)) + f * 7.3;
        vec2 i = floor(q);
        vec2 o = vec2(hash(i), hash(i + 9.0)) * 0.5 + 0.25;
        float d = length(q - i - o);
        float r = 0.08 + 0.13 * hash(i + 3.0);
        float a = smoothstep(r, r - 0.025, d) * (0.55 + 0.45 * smoothstep(r - 0.06, r, d));
        c += mix(u_mood, vec3(1.0, 0.75, 0.5), hash(i + 5.0) * 0.6) * a * 0.030 * step(0.35, hash(i + 11.0)) * (0.6 + 0.4 * sin(u_now.x * 0.5 + 9.0 * hash(i)));
    }
    float b1 = abs(p.x + 20.0 - (p.y - 34.0) * 0.55 + 1.6 * sin(u_now.x * 0.13)) / (2.0 + (34.0 - p.y) * 0.16);
    float b2 = abs(p.x - 20.0 + (p.y - 34.0) * 0.55 - 1.6 * sin(u_now.x * 0.11)) / (2.0 + (34.0 - p.y) * 0.16);
    c += u_mood * (exp(-b1 * b1 * 2.0) + exp(-b2 * b2 * 2.0)) * 0.045 * smoothstep(-6.0, 26.0, p.y);
    // C is every 7 white keys: x = -24 + 7 n is where a C begins
    float l = abs(mod(p.x + 24.0 + 3.5, 7.0) - 3.5);
    c += vec3(0.05, 0.06, 0.09) * smoothstep(0.06, 0.02, l) * step(abs(p.x), 26.0) * smoothstep(24.0, 4.0, p.y);
    c *= smoothstep(-9.0, -4.0, p.y);          // the dark floor
    gl_FragColor = vec4(sqrt(c) + (hash(gl_FragCoord.xy * 0.37) - 0.5) / 160.0, 1.0);
}
