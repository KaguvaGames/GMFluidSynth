// The demo's stage with five tin robots, worked out for every point of the picture: no models, no pictures. The script scr_fs_band says where
// their hands are and which bars, pipes and lamps are lit, all from the notes of the MIDI file.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;        // aspect, seconds, the light of the hall (0..1), the crash cymbal's swing
uniform vec4 u_eye;         // the camera: x, y, z, how near (focal length)
uniform vec4 u_at;          // what it looks at: x, y, z
uniform vec4 u_left[5];     // for strings, organ, bass, xylophone, drums: one hand x, y, z (beside the robot), how strongly it plays now
uniform vec4 u_right[5];    // the other hand x, y, z, how much the robot dips
uniform vec4 u_spot;        // the light on strings, organ, bass, xylophone
uniform vec4 u_spot2;       // the light on the drums; the xylophone's last bar (0..14) and its light; the bass drum's skin
uniform vec4 u_pipes[4];    // the organ's 15 pipes: how strongly each one sounds

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// where they stand (the same places are in scr_fs_band)
vec3 place(int i) {
    if (i == 0) return vec3(-1.95, 0.0, 0.75);
    if (i == 1) return vec3(4.35, 0.0, -0.55);
    if (i == 2) return vec3(-4.25, 0.0, -0.35);
    if (i == 3) return vec3(1.95, 0.0, 0.75);
    return vec3(0.0, 0.75, -1.75);
}
float pipe_light(float n) {
    if (n < 3.5) return n < 0.5 ? u_pipes[0].x : (n < 1.5 ? u_pipes[0].y : (n < 2.5 ? u_pipes[0].z : u_pipes[0].w));
    if (n < 7.5) return n < 4.5 ? u_pipes[1].x : (n < 5.5 ? u_pipes[1].y : (n < 6.5 ? u_pipes[1].z : u_pipes[1].w));
    if (n < 11.5) return n < 8.5 ? u_pipes[2].x : (n < 9.5 ? u_pipes[2].y : (n < 10.5 ? u_pipes[2].z : u_pipes[2].w));
    return n < 12.5 ? u_pipes[3].x : (n < 13.5 ? u_pipes[3].y : u_pipes[3].z);
}

// materials: 1 floor, 2 curtain, 3 wall, 4 brass, 5 dark, 6 wood, 7 steel, 8 varnish, 9 white, 10 skin of the drum, 11 keys, 12 audience,
// 13 foot lamp, 20+i paint of robot i, 30+i its eyes and chest lamp, 40 xylophone bars, 50 pipes, 60 strings
void robot(vec3 p, int i, vec4 l, vec4 r) {
    float f = float(i);
    vec3 q = p;
    float dip = r.w;
    // the feet stay, everything above dips and leans with the music
    vec3 g = vec3(abs(q.x) - 0.17, q.y, q.z);
    add(box(g - vec3(0.0, 0.07, 0.05), vec3(0.12, 0.07, 0.19), 0.05), 5.0);
    add(rod(g, vec3(0.0, 0.10, 0.0), vec3(-0.01, 0.55, 0.0), 0.055 + 0.010 * sin(q.y * 70.0)), 7.0);
    q.y += dip * 0.10;
    q.xy = turn(0.05 * sin(u_view.y * 1.3 + f * 2.0) + dip * 0.06 * (f == 0.0 || f == 2.0 ? 1.0 : -1.0)) * q.xy;
    // the body: a tin box or a drum, with a lamp and rivets
    vec3 b = q - vec3(0.0, 0.86, 0.0);
    float round_one = (i == 0 || i == 3) ? 1.0 : 0.0;
    float d = round_one > 0.5 ? can(b, 0.33 + 0.05 * cos(b.y * 3.6), 0.36) - 0.05 : box(b, vec3(0.38, 0.40, 0.27), 0.09);
    d -= 0.010 * smoothstep(0.012, 0.0, abs(abs(b.y) - 0.30) - 0.012);
    add(d, 20.0 + f);
    add(length(b - vec3(0.0, 0.10, round_one > 0.5 ? 0.37 : 0.27)) - 0.085, 30.0 + f);
    add(can((b - vec3(0.0, 0.10, round_one > 0.5 ? 0.36 : 0.26)).xzy, 0.115, 0.03), 4.0);
    add(can(q - vec3(0.0, 1.33, 0.0), 0.10 + 0.012 * sin(q.y * 90.0), 0.09), 7.0);
    // the head nods
    vec3 h = q - vec3(0.0, 1.40, 0.0);
    h.yz = turn(-0.10 - dip * 0.35) * h.yz;
    h.xy = turn(0.10 * sin(u_view.y * 1.7 + f)) * h.xy;
    h.y -= 0.24;
    if (i == 0) d = max(length(h * vec3(1.0, 0.92, 1.0)) - 0.29, -h.y - 0.20);
    else if (i == 3) d = soft(can(h + vec3(0.0, 0.07, 0.0), 0.25, 0.12) - 0.03, length(h - vec3(0.0, 0.05, 0.0)) - 0.27, 0.04);
    else if (i == 2) d = box(h, vec3(0.36, 0.20, 0.25), 0.07);
    else if (i == 1) d = box(h, vec3(0.25, 0.27, 0.24), 0.09);
    else d = box(h, vec3(0.31, 0.23, 0.25), 0.11);
    add(d, 20.0 + f);
    float deep = i == 0 || i == 3 ? 0.245 : 0.235;
    vec3 e = vec3(abs(h.x) - (i == 2 ? 0.16 : 0.115), h.y - 0.045, h.z - deep);
    add(can(e.xzy, 0.088, 0.035) - 0.008, 4.0);
    add(ball(e - vec3(0.0, 0.0, 0.025), vec3(0.068, 0.068, 0.045)), 30.0 + f);
    add(box(h - vec3(0.0, -0.125, deep - 0.005), vec3(0.12, 0.030, 0.03), 0.01), 5.0);
    add(can(vec3(abs(h.x) - (i == 2 ? 0.37 : 0.29), h.yz).yxz, 0.075, 0.05) - 0.01, 7.0);
    // what makes each one itself
    if (i == 1) {                                   // a top hat
        add(can(h - vec3(0.0, 0.29, 0.0), 0.32, 0.012) - 0.01, 5.0);
        add(can(h - vec3(0.0, 0.46, 0.0), 0.20 + 0.10 * (h.y - 0.44), 0.17) - 0.01, 5.0);
        add(can(h - vec3(0.0, 0.34, 0.0), 0.212, 0.03), 4.0);
    }
    else if (i == 4) {                              // two feelers
        vec3 a = vec3(abs(h.x), h.yz);
        add(rod(a, vec3(0.14, 0.2, 0.0), vec3(0.24, 0.44, 0.0), 0.014), 7.0);
        add(length(a - vec3(0.24, 0.46, 0.0)) - 0.048, 30.0 + f);
    }
    else if (i == 2) {                              // a flat cap
        add(ball(h - vec3(0.0, 0.20, 0.0), vec3(0.34, 0.12, 0.28)), 5.0);
        add(ball(h - vec3(0.0, 0.19, 0.26), vec3(0.24, 0.025, 0.14)), 5.0);
    }
    else {
        add(rod(h, vec3(0.0, 0.25, 0.0), vec3(0.03 * sin(u_view.y * 9.0) * dip, 0.44, 0.0), 0.014), 7.0);
        add(length(h - vec3(0.03 * sin(u_view.y * 9.0) * dip, 0.47, 0.0)) - 0.052, 30.0 + f);
    }
    if (i == 0) {                                   // a bow tie
        vec3 t = vec3(abs(q.x), q.y - 1.27, q.z - 0.30);
        add(max(abs(t.y) - 0.02 - t.x * 0.55, max(t.x - 0.15, abs(t.z) - 0.03)) * 0.8, 24.0);
    }
    // arms like hoses
    for (int k = 0; k < 2; k++) {
        float side = k == 0 ? -1.0 : 1.0;
        vec3 hand = k == 0 ? l.xyz : r.xyz;
        vec3 s = vec3(0.42 * side, 1.12 - dip * 0.10, 0.0);
        vec3 mid = (s + hand) * 0.5 + vec3(0.16 * side, -0.16, -0.05);
        float ring = 0.050 + 0.007 * sin(length(p - s) * 95.0);
        add(soft(rod(p, s, mid, ring), rod(p, mid, hand, ring), 0.06) * 0.9, 7.0);
        add(length(p - s) - 0.10, 20.0 + f);
        add(length(p - hand) - 0.078, 5.0);
    }
}
void fiddle(vec3 p, vec4 r) {
    // the violin points to the side; the bow goes through the other hand
    vec3 q = p - vec3(-0.30, 1.34, 0.36);
    q.xz = turn(-0.55) * q.xz;
    q.xy = turn(-0.12) * q.xy;
    float d = soft(ball(q, vec3(0.21, 0.055, 0.17)), ball(q + vec3(0.26, 0.0, 0.0), vec3(0.17, 0.055, 0.13)), 0.05);
    add(d * 0.8, 8.0);
    add(box(q + vec3(0.52, -0.03, 0.0), vec3(0.24, 0.02, 0.028), 0.01), 5.0);
    add(length(q + vec3(0.78, -0.03, 0.0)) - 0.04, 8.0);
    add(box(q + vec3(0.30, -0.062, 0.0), vec3(0.42, 0.004, 0.016), 0.0), 60.0);
    vec3 dir = normalize(vec3(0.80, 0.27, 0.53));
    vec3 a = r.xyz;
    add(rod(p, a + dir * 0.05, a - dir * 0.98, 0.013), 6.0);
    add(rod(p, a + dir * 0.02 + vec3(0.0, -0.035, 0.0), a - dir * 0.96 + vec3(0.0, -0.022, 0.0), 0.008), 9.0);
}
void big_bass(vec3 p) {
    vec3 q = p - vec3(-0.46, 0.0, 0.46);
    q.xy = turn(-0.07) * q.xy;
    q.yz = turn(0.10) * q.yz;
    float d = soft(ball(q - vec3(0.0, 0.52, 0.0), vec3(0.42, 0.36, 0.15)), ball(q - vec3(0.0, 1.02, 0.0), vec3(0.31, 0.28, 0.14)), 0.12);
    add(d * 0.8, 8.0);
    add(box(q - vec3(0.0, 1.52, 0.09), vec3(0.045, 0.48, 0.035), 0.02), 5.0);
    add(box(q - vec3(0.0, 2.06, 0.05), vec3(0.055, 0.10, 0.05), 0.03), 8.0);
    add(rod(vec3(abs(q.x), abs(q.y - 2.06) - 0.045, q.z), vec3(0.04, 0.0, 0.05), vec3(0.13, 0.0, 0.05), 0.018), 4.0);
    add(box(q - vec3(0.0, 0.72, 0.155), vec3(0.10, 0.012, 0.03), 0.005), 6.0);
    add(rod(q, vec3(0.0, 0.0, 0.0), vec3(0.0, 0.2, 0.0), 0.02), 7.0);
    vec3 s = vec3(abs(abs(q.x) - 0.026) - 0.013, q.y - 1.2, q.z - 0.165);
    add(box(s, vec3(0.004, 0.82, 0.004), 0.0), 60.0);
}
void xylophone(vec3 p, vec4 l, vec4 r) {
    vec3 q = p - vec3(0.0, 0.90, 0.66);
    float n = clamp(floor(q.x / 0.152 + 7.5), 0.0, 14.0);
    vec3 b = vec3(q.x - (n - 7.0) * 0.152, q.y - 0.05, q.z);
    add(box(b, vec3(0.062, 0.020, 0.30 - n * 0.009), 0.012), 40.0);
    add(box(vec3(q.x, q.y, abs(q.z) - 0.20 + abs(q.x) * 0.0), vec3(1.16, 0.03, 0.03), 0.01), 6.0);
    // tubes below the bars, longer for the low ones
    float t = 0.20 - n * 0.008;
    add(can(b - vec3(0.0, -0.16 - t, 0.0), 0.045, t), 4.0);
    add(rod(vec3(abs(q.x) - 1.12, q.y, abs(q.z)), vec3(0.0, 0.0, 0.18), vec3(0.06, -0.88, 0.26), 0.028), 5.0);
    for (int k = 0; k < 2; k++) {
        vec3 a = k == 0 ? l.xyz : r.xyz;
        add(rod(p, a, a + vec3(0.0, -0.13, 0.36), 0.013), 6.0);
        add(length(p - a - vec3(0.0, -0.13, 0.36)) - 0.050, 24.0);
    }
}
void drums(vec3 p, vec4 l, vec4 r) {
    vec3 q = p - vec3(0.0, 0.50, 0.78);
    add(can(q.xzy, 0.50, 0.20), 24.0);
    add(max(abs(length(q.xy) - 0.505) - 0.025, abs(abs(q.z) - 0.20) - 0.025), 4.0);
    add(can((q - vec3(0.0, 0.0, 0.20 + 0.012 * u_spot2.w)).xzy, 0.47, 0.012), 10.0);
    q = p - vec3(-0.62, 0.84, 0.48);
    add(can(q, 0.27, 0.09), 22.0);
    add(can(q - vec3(0.0, 0.095, 0.0), 0.262, 0.008), 9.0);
    add(max(abs(length(q.xz) - 0.275) - 0.012, abs(abs(q.y) - 0.085) - 0.014), 4.0);
    add(rod(q, vec3(0.0, -0.1, 0.0), vec3(0.0, -0.84, 0.0), 0.022), 7.0);
    q = p - vec3(0.66, 1.02, 0.44);
    add(max(abs(abs(q.y) - 0.018 + 0.05 * length(q.xz)) - 0.006, length(q.xz) - 0.27) * 0.8, 4.0);
    add(rod(q, vec3(0.0, 0.10, 0.0), vec3(0.0, -1.0, 0.0), 0.018), 7.0);
    q = p - vec3(-1.02, 1.62, 0.20);
    add(rod(q, vec3(0.0, 0.05, 0.0), vec3(-0.08, -1.6, 0.0), 0.018), 7.0);
    q.xy = turn(0.22 + 0.35 * u_view.w * sin(u_view.y * 17.0)) * q.xy;
    add(max(abs(q.y + 0.16 * length(q.xz) * length(q.xz)) - 0.008, length(q.xz) - 0.36) * 0.7, 4.0);
    for (int k = 0; k < 2; k++) {
        vec3 a = k == 0 ? l.xyz : r.xyz;
        add(rod(p, a + vec3(0.0, 0.03, -0.05), a + vec3(0.0, -0.10, 0.34), 0.016), 6.0);
    }
}
void organ(vec3 p) {
    vec3 q = p - vec3(0.0, 0.0, 0.62);
    add(box(q - vec3(0.0, 0.46, 0.05), vec3(0.88, 0.46, 0.20), 0.03), 6.0);
    add(box(q - vec3(0.0, 0.955, -0.02), vec3(0.76, 0.025, 0.17), 0.008), 11.0);
    add(box(vec3(abs(q.x) - 0.84, q.y - 0.97, q.z - 0.03), vec3(0.06, 0.09, 0.22), 0.02), 6.0);
    add(max(can(vec3(mod(q.x + 0.09, 0.18) - 0.09, q.y - 0.72, q.z - 0.26).xzy, 0.028, 0.03), abs(q.x) - 0.75), 4.0);
}
vec4 left_hand(int i) { return i == 0 ? u_left[0] : (i == 1 ? u_left[1] : (i == 2 ? u_left[2] : (i == 3 ? u_left[3] : u_left[4]))); }
vec4 right_hand(int i) { return i == 0 ? u_right[0] : (i == 1 ? u_right[1] : (i == 2 ? u_right[2] : (i == 3 ? u_right[3] : u_right[4]))); }
// only the nearest robot is worked out, the others are balls of air around them
void band(vec3 p) {
    float first = 100.0;
    float second = 100.0;
    int i = 0;
    for (int k = 0; k < 5; k++) {
        vec3 q = p - place(k);
        float far = length(vec3(max(abs(q.x) - (k == 3 ? 0.35 : 0.12), 0.0), max(abs(q.y - 1.1) - 0.62, 0.0), q.z - 0.3)) - 0.98;
        if (far < first) { second = first; first = far; i = k; }
        else if (far < second) second = far;
    }
    best.x = min(best.x, max(second, 0.12));
    if (first > 0.25) { best.x = min(best.x, first); return; }
    vec3 q = p - place(i);
    vec4 l = left_hand(i);
    vec4 r = right_hand(i);
    robot(q, i, l, r);
    if (i == 0) fiddle(q, r);
    else if (i == 1) organ(q);
    else if (i == 2) big_bass(q);
    else if (i == 3) xylophone(q, l, r);
    else drums(q, l, r);
}
vec2 map(vec3 p) {
    // the stage ends at z = 2.6; the hall lies lower
    float d = max(p.y, p.z - 2.6);
    best = vec2(min(p.z < 2.7 ? max(p.y, 0.0) + max(p.z - 2.6, 0.0) : 9.0, p.y + 1.4), 1.0);
    if (p.z > 2.55) best.x = min(max(d, 0.0) < 0.001 ? p.y : length(vec2(max(p.y, 0.0), max(p.z - 2.6, 0.0))), p.y + 1.4);
    // the back wall with the pipes
    add(p.z + 4.3, 3.0);
    if (p.z < -2.2) {
        float n = clamp(floor(p.x / 0.60 + 7.5), 0.0, 14.0);
        float m = abs(n - 7.0);
        float tall = 2.35 - 0.10 * m + 0.35 * cos(m * 0.9);
        vec3 q = vec3(p.x - (n - 7.0) * 0.60, p.y - 1.1, p.z + 3.5);
        float w = 0.215;
        float t = can(q - vec3(0.0, tall, 0.0), w, tall);
        t = min(t, can(q - vec3(0.0, -0.30, 0.0), 0.05 + 0.55 * (q.y + 0.60) * 0.5, 0.31));
        t = max(t, -box(q - vec3(0.0, 0.30, 0.20), vec3(0.12, 0.09, 0.10), 0.02));
        add(t * 0.8, 50.0);
        add(box(p - vec3(0.0, 0.25, -3.5), vec3(4.7, 0.28, 0.42), 0.04), 6.0);
    }
    else best.x = min(best.x, p.z + 2.9);
    // the drummer's round platform
    add(can(p - vec3(0.0, 0.36, -1.75), 1.55, 0.36) - 0.02, 6.0);
    add(max(abs(length(p.xz - vec2(0.0, -1.75)) - 1.575) - 0.02, abs(p.y - 0.62) - 0.05), 4.0);
    // curtains: two at the sides, one above
    float fold = 0.13 * sin(p.x * 11.0) + 0.05 * sin(p.x * 23.0 + 1.0);
    float side = abs(p.x) - 5.55 - 0.9 * smoothstep(1.4, 3.2, p.y) * smoothstep(5.0, 3.0, p.y) * -1.0 ;
    add(max(abs(p.z - 1.9 - fold) - 0.05, -(side)) * 0.55, 2.0);
    float swag = 4.55 - 0.45 * abs(sin(p.x * 0.62 + 1.5708));
    add(max(abs(p.z - 2.15 - fold * 0.8) - 0.05, swag - p.y) * 0.55, 2.0);
    // foot lamps
    vec3 f = vec3(mod(p.x + 0.5, 1.0) - 0.5, p.y - 0.05, p.z - 2.42);
    if (abs(p.x) < 5.4) add(length(f) - 0.095, 13.0);
    // the audience: tin heads seen from behind
    if (p.z > 2.8) {
        float row = p.z > 4.6 ? 1.0 : 0.0;
        float n = floor(p.x / 0.92 + 0.5 * row);
        float who = hash(vec2(n, row + 3.0));
        vec3 q = vec3(p.x - (n + 0.5 - 0.5 * row) * 0.92, p.y + 0.30 + 0.12 * row + 0.12 * who - 0.045 * abs(sin(u_view.y * 4.0 + who * 6.0)) * u_view.z, p.z - 3.9 - 1.4 * row);
        float hd = who < 0.5 ? box(q, vec3(0.24, 0.20, 0.20), 0.08) : length(q * vec3(1.0, 0.95, 1.0)) - 0.25;
        hd = min(hd, rod(q, vec3(0.0, 0.2, 0.0), vec3(0.0, 0.40, 0.0), 0.014));
        hd = min(hd, length(q - vec3(0.0, 0.42, 0.0)) - 0.04);
        hd = min(hd, can(q + vec3(0.0, 0.58, 0.0), 0.30, 0.28) - 0.05);
        add(hd * 0.9, 12.0);
    }
    band(p);
    return best;
}
vec3 normal(vec3 p) {
    vec3 n = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float k = float(i);
        vec3 e = vec3(k == 0.0 || k == 3.0 ? 1.0 : -1.0, k > 1.5 ? 1.0 : -1.0, k == 1.0 || k == 3.0 ? 1.0 : -1.0);
        n += e * map(p + e * 0.0025).x;
    }
    return normalize(n);
}
float shadow(vec3 p, vec3 l) {
    float t = 0.05;
    float k = 1.0;
    for (int i = 0; i < 20; i++) {
        float d = map(p + l * t).x;
        k = min(k, 10.0 * d / t);
        t += clamp(d, 0.04, 0.5);
        if (k < 0.02 || t > 4.5) break;
    }
    return clamp(k, 0.0, 1.0);
}
vec3 paint(float i) {
    if (i < 0.5) return vec3(0.03, 0.42, 0.50);
    if (i < 1.5) return vec3(0.30, 0.12, 0.52);
    if (i < 2.5) return vec3(0.62, 0.05, 0.04);
    if (i < 3.5) return vec3(0.85, 0.46, 0.03);
    return vec3(0.10, 0.42, 0.10);
}
vec3 beam(float i) {
    if (i < 0.5) return vec3(0.35, 0.85, 1.0);
    if (i < 1.5) return vec3(0.75, 0.50, 1.0);
    if (i < 2.5) return vec3(1.0, 0.52, 0.38);
    if (i < 3.5) return vec3(1.0, 0.80, 0.35);
    return vec3(0.55, 1.0, 0.50);
}
float spot(int i) { return i == 0 ? u_spot.x : (i == 1 ? u_spot.y : (i == 2 ? u_spot.z : (i == 3 ? u_spot.w : u_spot2.x))); }
float plays(float i) { return i < 0.5 ? u_left[0].w : (i < 1.5 ? u_left[1].w : (i < 2.5 ? u_left[2].w : (i < 3.5 ? u_left[3].w : u_left[4].w))); }
vec3 lamp_at(int i) { vec3 c = place(i); return vec3(c.x * 0.55, 6.6, c.z + 3.6); }
vec3 rainbow(float t) { return 0.5 + 0.5 * cos(6.2832 * (t * 0.80 + vec3(0.0, 0.67, 0.33))); }

vec3 shade(vec3 p, vec3 rd, float id, vec3 n) {
    vec3 col = vec3(0.4);
    vec3 glow = vec3(0.0);
    float shine = 0.2;
    float hard = 24.0;
    float metal = 0.0;
    if (id < 1.5) {
        float row = floor(p.x / 0.34);
        float gap = smoothstep(0.0, 0.03, abs(fract(p.x / 0.34) - 0.5) * -1.0 + 0.5);
        col = mix(vec3(0.16, 0.075, 0.035), vec3(0.30, 0.15, 0.07), hash(vec2(row, floor(p.z / 2.3 + hash(vec2(row, 1.0)))))) * (0.75 + 0.4 * noise(vec2(p.x * 40.0, p.z * 3.0))) * (0.4 + 0.6 * gap);
        if (p.y < -0.05) { col = vec3(0.10, 0.012, 0.02); if (abs(p.y + 0.17) < 0.03) col = vec3(0.5, 0.3, 0.08); }
        shine = 0.7; hard = 50.0;
    }
    else if (id < 2.5) { col = vec3(0.42, 0.015, 0.03) * (0.8 + 0.3 * noise(p.xy * 30.0)); if (abs(p.y - 4.55 + 0.45 * abs(sin(p.x * 0.62 + 1.5708))) < 0.10 && p.z > 2.0) col = vec3(0.75, 0.48, 0.12); shine = 0.15; }
    else if (id < 3.5) { col = vec3(0.05, 0.035, 0.09) * (0.8 + 0.5 * noise(p.xy * 3.0)); }
    else if (id < 4.5) { col = vec3(0.85, 0.52, 0.16); shine = 1.2; metal = 1.0; }
    else if (id < 5.5) { col = vec3(0.035, 0.035, 0.045); shine = 0.7; }
    else if (id < 6.5) { col = mix(vec3(0.20, 0.085, 0.035), vec3(0.38, 0.18, 0.075), noise(vec2((p.x + p.z) * 4.0, p.y * 34.0))); shine = 0.4; }
    else if (id < 7.5) { col = vec3(0.50, 0.53, 0.58); shine = 1.0; metal = 1.0; }
    else if (id < 8.5) { col = mix(vec3(0.42, 0.11, 0.025), vec3(0.62, 0.23, 0.05), noise(p.xy * vec2(30.0, 4.0))); shine = 1.0; hard = 60.0; }
    else if (id < 9.5) col = vec3(0.85, 0.82, 0.75);
    else if (id < 10.5) {
        vec2 q = p.xy - vec2(0.0, 1.25);
        float r = length(q);
        col = vec3(0.86, 0.80, 0.66);
        // a cogwheel painted on the skin
        float a = atan(q.y, q.x);
        float cog = 0.27 + 0.035 * smoothstep(-0.3, 0.3, sin(a * 10.0 + u_view.y * 0.6));
        if (r < cog && r > 0.13) col = vec3(0.62, 0.05, 0.04);
        if (r < 0.075) col = vec3(0.62, 0.05, 0.04);
        glow = col * u_spot2.w * 0.5;
    }
    else if (id < 11.5) {
        float k = fract(p.x / 0.066);
        col = vec3(0.86, 0.83, 0.76) * (0.3 + 0.7 * smoothstep(0.0, 0.12, min(k, 1.0 - k)));
        float o = mod(floor(p.x / 0.066 + 0.5), 7.0);
        if (abs(fract(p.x / 0.066 + 0.5) - 0.5) < 0.28 && o != 0.0 && o != 3.0 && p.z < 0.06) col = vec3(0.02);
    }
    else if (id < 12.5) { col = vec3(0.05, 0.06, 0.10); shine = 0.7; metal = 1.0; }
    else if (id < 13.5) { col = vec3(0.9, 0.6, 0.3); glow = vec3(1.0, 0.55, 0.20) * (0.35 + 1.5 * u_view.z); }
    else if (id < 29.5) { col = paint(id - 20.0); shine = 1.1; hard = 70.0; col *= 0.85 + 0.25 * noise(p.xy * 9.0 + p.z * 7.0); }
    else if (id < 39.5) { float k = plays(id - 30.0); col = vec3(0.2); glow = mix(beam(id - 30.0), vec3(1.0, 0.95, 0.8), 0.45 * k) * (0.35 + 2.4 * k) * (0.25 + 0.75 * spot(int(id - 29.5))); }
    else if (id < 40.5) {
        float k = clamp(floor((p.x - 1.95) / 0.152 + 7.5), 0.0, 14.0);
        col = rainbow(k / 15.0) * vec3(0.8, 0.7, 0.8) + 0.03;
        float at = 1.0 - smoothstep(0.4, 0.6, abs(k - u_spot2.y));
        glow = (col + 0.25) * at * u_spot2.z * 1.9;
        shine = 0.9;
    }
    else if (id < 50.5) {
        float k = clamp(floor(p.x / 0.60 + 7.5), 0.0, 14.0);
        float on = pipe_light(k);
        col = vec3(0.62, 0.42, 0.20);
        metal = 1.0; shine = 1.0;
        glow = (vec3(0.55, 0.28, 1.0) * exp(-abs(p.y - 1.4) * 1.1) * 1.8 + vec3(0.30, 0.12, 0.55) * 0.6) * on;
        if (abs(p.y - 1.4) < 0.10 && p.z < -3.30) glow = vec3(1.0, 0.75, 1.0) * (0.06 + 2.2 * on);
    }
    else { col = vec3(0.9, 0.9, 0.85); glow = vec3(0.6, 0.45, 0.3) * (p.x < -3.0 ? plays(2.0) : plays(0.0)); }

    // light: a dim hall, a warm lamp from the front, the five spots
    float dark = clamp(map(p + n * 0.14).x / 0.14, 0.0, 1.0) * 0.65 + 0.35;
    vec3 light = vec3(0.10, 0.10, 0.17) * (0.55 + 0.45 * n.y) * (0.6 + u_view.z);
    vec3 l = normalize(vec3(0.5, 5.0, 8.0) - p);
    float front = p.z > 2.75 ? 0.0 : 1.0;
    light += vec3(1.0, 0.80, 0.58) * max(dot(n, l) * 0.8 + 0.2, 0.0) * (0.04 + 0.52 * u_view.z) * front * (id > 2.5 && id < 3.5 ? 0.35 : 1.0);
    vec3 half_way = normalize(l - rd);
    vec3 gloss = vec3(1.0, 0.85, 0.65) * pow(max(dot(n, half_way), 0.0), hard) * (0.15 + 0.7 * u_view.z) * front;
    // foot lamps light from below
    light += vec3(1.0, 0.50, 0.22) * max(dot(n, normalize(vec3(0.0, 0.3 - p.y, 2.6 - p.z))), 0.0) * exp(-(2.5 - p.z) * 0.5) * 0.55 * u_view.z * front;
    float near = 0.0;
    int who = -1;
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 5; i++) {
        vec3 a = lamp_at(i);
        vec3 c = place(i) + vec3(0.0, 0.9, 0.2);
        vec3 v = p - a;
        float r = length(v);
        v /= r;
        float cone = smoothstep(0.965, 0.988, dot(v, normalize(c - a))) * spot(i) * front;
        if (cone < 0.003) continue;
        if (cone > near) { near = cone; who = i; }
        vec3 b = beam(float(i)) * 0.55 + 0.45;
        sum += b * cone * max(dot(n, -v) * 0.9 + 0.1, 0.0) * 3.0;
        gloss += b * cone * pow(max(dot(n, normalize(-v - rd)), 0.0), hard) * 1.4;
    }
    if (who >= 0) {
        vec3 a = who == 0 ? lamp_at(0) : (who == 1 ? lamp_at(1) : (who == 2 ? lamp_at(2) : (who == 3 ? lamp_at(3) : lamp_at(4))));
        float s = shadow(p + n * 0.02, normalize(a - p));
        sum *= 0.12 + 0.88 * s;
        gloss *= 0.3 + 0.7 * s;
    }
    light += sum;
    // tin mirrors the stage around it: bright bands above, warm below
    vec3 m = reflect(rd, n);
    float edge = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
    vec3 round_about = mix(vec3(0.20, 0.07, 0.04), vec3(0.10, 0.09, 0.18), smoothstep(-0.3, 0.3, m.y)) + vec3(1.0, 0.8, 0.6) * smoothstep(0.55, 0.75, m.y) * smoothstep(0.95, 0.8, m.y) * 0.8;
    round_about *= 0.25 + 0.9 * u_view.z + near;
    vec3 outc = col * light * dark * mix(1.0, 0.65, metal) * 1.05 + round_about * mix(vec3(0.04 + 0.3 * edge), col * 0.9, metal) * shine * dark + gloss * shine * mix(vec3(1.0), col * 1.6, metal) + glow;
    return outc;
}
void main() {
    vec2 s = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    vec3 ro = u_eye.xyz;
    vec3 w = normalize(u_at.xyz - ro);
    vec3 u = normalize(cross(w, vec3(0.0, 1.0, 0.0)));
    vec3 v = cross(u, w);
    vec3 rd = normalize(w * u_eye.w + u * s.x + v * s.y);
    vec3 col = vec3(0.0);
    float far = 30.0;
    // twice: what you see, and what the polished floor mirrors
    vec3 o1 = ro;
    vec3 d1 = rd;
    float part = 1.0;
    for (int turn_no = 0; turn_no < 2; turn_no++) {
        float t = 0.0;
        float id = 0.0;
        float most = turn_no == 0 ? 30.0 : 9.0;
        for (int i = 0; i < 100; i++) {
            if (turn_no == 1 && i > 40) break;
            vec2 h = map(o1 + d1 * t);
            if (h.x < 0.0012 * t + 0.0006) { id = h.y; break; }
            t += h.x * 0.92;
            if (t > most) break;
        }
        if (turn_no == 0) far = min(t, 30.0);
        if (id < 0.5) break;
        vec3 p = o1 + d1 * t;
        vec3 n = normal(p);
        vec3 c = shade(p, d1, id, n);
        float mirror = id < 1.5 && p.y > -0.05 && n.y > 0.9 ? 0.10 + 0.5 * pow(1.0 - max(dot(n, -d1), 0.0), 3.0) : 0.0;
        if (turn_no == 1) mirror = 0.0;
        col += c * part * (1.0 - mirror);
        part = mirror;
        if (part < 0.01) break;
        o1 = p + n * 0.02;
        d1 = reflect(d1, normalize(n + vec3(0.02 * (noise(p.xz * vec2(60.0, 5.0)) - 0.5), 0.0, 0.0)));
    }
    // the beams of the spots in the dusty air
    for (int i = 0; i < 5; i++) {
        vec3 a = lamp_at(i);
        vec3 b = normalize(place(i) + vec3(0.0, 0.2, 0.2) - a);
        vec3 o = ro - a;
        float k = dot(rd, b);
        float t = (k * dot(o, b) - dot(o, rd)) / max(1.0 - k * k, 0.001);
        t = clamp(t, 0.0, far);
        vec3 q = o + rd * t;
        float along = dot(q, b);
        float wide = 0.10 + along * 0.155;
        float off = length(q - b * along) / wide;
        float dust = 0.75 + 0.5 * noise(vec2(along * 1.3 - u_view.y * 0.25 + float(i) * 7.0, off * 2.0));
        col += beam(float(i)) * exp(-off * off * 1.6) * step(0.0, along) * smoothstep(8.0, 2.0, along) * 0.24 * spot(i) * dust;
    }
    col = col * 1.25;
    col = col / (1.0 + max(max(col.r, col.g), col.b) * 0.42);
    col = pow(max(col, 0.0), vec3(0.4545 * 1.12)) ;
    col *= 1.0 - 0.32 * dot(v_uv - 0.5, v_uv - 0.5) * 2.0;
    gl_FragColor = vec4(col + (hash(v_uv * 917.0 + fract(u_view.y)) - 0.5) / 255.0, 1.0);
}
