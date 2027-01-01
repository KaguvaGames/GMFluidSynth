// The dark hall behind the notes: soft lights far away, two beams, and thin lines above every C
precision highp float;
varying vec2 v_uv;          // in the piano's units: x from its middle, height above the keys
uniform vec4 u_now;         // seconds, how loud the music is (0 to 1), the cathedral (0 to 1), how much is played (0 to 1)
uniform vec4 u_lamps[10];   // the lights on the wall, behind the notes just played: x, -, how strong (below 0: the left hand), -
uniform vec3 u_right;
uniform vec3 u_left;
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
    // a cathedral: tall windows with pointed arches, coloured glass, and light that falls from them
    if (u_now.z > 0.001) {
        float n = floor(p.x / 11.0 + 0.5);
        vec2 q = vec2(p.x - n * 11.0, p.y - 3.0);
        float tall = 17.0 - 0.9 * abs(n);
        float side = abs(q.x);
        float arch = q.y < tall ? side - 3.0 : length(vec2(side + 3.0, q.y - tall)) - 6.0;         // two circles meet in the point
        arch = max(arch, -q.y);
        float in_ = smoothstep(0.12, -0.12, arch);
        vec2 g = vec2(abs(mod(q.x + 0.75, 1.5) - 0.75), abs(mod(q.y, 2.2) - 1.1));
        float lead = smoothstep(0.10, 0.03, min(g.x, g.y)) + smoothstep(0.20, 0.08, abs(arch + 0.35));
        vec2 cell = floor(vec2((q.x + 0.75) / 1.5, q.y / 2.2)) + n * 3.0;
        vec3 glass = mix(u_mood, mix(vec3(1.0, 0.55, 0.15), vec3(0.2, 0.45, 1.0), step(0.5, hash(cell + 2.0))), 0.62 * hash(cell));
        float light = (0.07 + 0.12 * hash(cell + 7.0) + 0.20 * u_now.y) * (0.75 + 0.25 * sin(u_now.x * 0.7 + 6.0 * hash(cell)));
        c = mix(c, glass * light * (1.0 - 0.9 * clamp(lead, 0.0, 1.0)) + 0.004, in_ * u_now.z);
        c += (vec3(0.10, 0.085, 0.075) * smoothstep(0.55, 0.1, abs(arch - 0.45)) + glass * 0.05 * exp(-max(arch, 0.0) * 0.8)) * u_now.z * (1.0 - in_) * step(0.0, q.y + 0.5);
        c += u_mood * 0.03 * u_now.z * smoothstep(3.4, 0.0, abs(side - 0.0)) * smoothstep(tall + 5.0, 0.0, q.y);
    }
    // the music lights the wall: a pool of light behind every key that sounds, higher when much is played, on slats of wood that catch it
    vec3 lit = vec3(0.0);
    float high = 5.0 + 9.0 * u_now.w;
    for (int k = 0; k < 10; k++) {
        float s = u_lamps[k].z, x = p.x - u_lamps[k].x * 0.95;
        float slat = fract(p.x / 1.75);
        float side = smoothstep(0.0, 0.10, slat) * smoothstep(1.0, 0.90, slat) * (0.80 + 0.40 * (slat - 0.5) * clamp(-x * 0.4, -1.0, 1.0));     // round: brighter towards the light
        float y = max(p.y - 1.0, 0.0) / high;
        lit += (s < 0.0 ? u_left : u_right) * abs(s) * side * exp(-x * x / 14.0 - y * y);
    }
    lit = lit / (1.0 + 0.6 * max(max(lit.r, lit.g), lit.b));
    c += lit * (0.05 + 0.20 * u_now.w) * (1.0 - 0.6 * u_now.z);
    c *= smoothstep(-9.0, -4.0, p.y);          // the dark floor
    gl_FragColor = vec4(sqrt(c) + (hash(gl_FragCoord.xy * 0.37) - 0.5) / 160.0, 1.0);
}
