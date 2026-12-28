precision highp float;
varying vec3 v_place;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_key;
uniform vec3 u_eye;
uniform vec4 u_lamps[10];           // the notes that sound now: x, height, how bright (below 0: the left hand), -
uniform vec3 u_right;               // the colours of the two hands
uniform vec3 u_left;
void main() {
    vec3 n = normalize(v_normal);
    vec3 e = normalize(u_eye - v_place);
    vec3 m = reflect(-e, n);
    vec3 c = v_colour.rgb * v_colour.rgb;
    float key = v_colour.a < 0.9 ? 1.0 : 0.0;
    // the lamp above the player, and the dark of the hall
    vec3 l = normalize(vec3(-0.35, -0.55, 0.85));
    float close = 1.0 - 0.55 * smoothstep(3.6, 6.4, v_place.y) * key;                       // in the shadow of the board behind
    vec3 light = vec3(0.16, 0.18, 0.26) + vec3(0.85, 0.77, 0.66) * max(dot(n, l), 0.0) * close * smoothstep(38.0, 12.0, abs(v_place.x) + 4.0);
    vec3 shine = vec3(0.55, 0.50, 0.44) * pow(max(dot(m, l), 0.0), 60.0) + vec3(0.10, 0.12, 0.20) * smoothstep(0.35, 0.9, m.z) * 0.6;
    for (int i = 0; i < 10; i++) {
        vec4 a = u_lamps[i];
        vec3 v = vec3(a.x, 6.2, a.y) - v_place;
        float d = dot(v, v);
        vec3 h = (a.z < 0.0 ? u_left : u_right) * abs(a.z);
        v /= sqrt(d);
        light += h * (max(dot(n, v), 0.0) * 0.85 + 0.15) * 3.4 / (1.2 + d * 0.55);
        shine += h * pow(max(dot(m, v), 0.0), 26.0) * 4.0 / (2.0 + d * 0.16);
    }
    float edge = pow(1.0 - max(dot(n, e), 0.0), 4.0);
    c = c * light + shine * (v_colour.a * 0.8 + 0.25 * edge);
    // a key that is held glows in the colour of its hand
    vec3 hand = v_key.x < 0.0 ? u_left : u_right;
    float on = abs(v_key.x);
    c = mix(c, hand * (0.75 + 0.35 * n.z) * (v_key.y > 0.5 ? 0.75 : 1.0) + c * 0.25, on * 0.72 * smoothstep(-0.6, 0.1, v_place.z));
    c = c / (1.0 + 0.35 * max(max(c.r, c.g), c.b));
    gl_FragColor = vec4(sqrt(c), 1.0);
}
