precision highp float;
varying vec2 v_at;
varying vec3 v_half;
varying vec4 v_colour;
varying float v_z;
uniform vec4 u_line;        // the height of the edge where they go in; 1: the mirror image below it; the height where they fade in; brightness
void main() {
    vec3 c = v_colour.rgb * v_colour.rgb;
    if (v_half.y < 0.0) {
        // light only: a round spark, or a beam that gets thinner upwards
        float a = v_half.y < -2.5 ? pow(max(1.0 - abs(length(v_at) - 0.86) * 8.0, 0.0), 2.0) : v_half.y > -1.5 ? pow(max(1.0 - length(v_at), 0.0), 2.0) : pow(max(1.0 - abs(v_at.x), 0.0), 2.0) * pow(max(1.0 - v_at.y, 0.0), 1.6);
        if (v_half.y < -2.5) a *= smoothstep(u_line.x - 0.4, u_line.x + 3.0, v_z);        // a ring fades out behind the piano
        gl_FragColor = vec4(c * a * v_colour.a * v_half.z, 0.0);
        return;
    }
    float past = u_line.y > 0.5 ? u_line.x - v_z : v_z - u_line.x;
    if (past < 0.0) discard;
    float up = u_line.y > 0.5 ? 1.0 : 0.0;
    vec2 h = v_half.xy;
    float r = min(0.24, min(h.x, h.y));
    vec2 q = abs(v_at) - h + r;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
    // is it in the edge now?
    float scale = u_line.y > 0.5 ? 0.6 : 1.0;
    float on = step(past, (v_at.y + h.y) * scale + 0.0001);
    float inside = smoothstep(0.03, -0.03, d);
    float loud = v_half.z;
    vec3 body = mix(c, c * c, 0.55) * (0.62 + 0.60 * loud) * (0.72 + 0.28 * smoothstep(h.x, -h.x, v_at.x));
    body += (c * 0.8 + 0.05) * smoothstep(-0.13, -0.02, d) * 0.7;                                       // a bright rim
    body = mix(body, c * 1.45 + 0.10, on * (0.45 + 0.55 * exp(-past * 1.1)));
    vec3 glow = c * exp(-max(d, 0.0) * 4.2) * (0.16 + 0.30 * loud + 0.75 * on) * (1.0 - inside);
    glow *= smoothstep(0.75, 0.45, max(d, 0.0));
    float fade = smoothstep(u_line.z, u_line.z - 9.0, v_z) * u_line.w;
    if (up > 0.5) fade = u_line.w * exp(-past * 0.5);
    body = body / (1.0 + 0.35 * max(max(body.r, body.g), body.b));
    gl_FragColor = vec4(sqrt(body) * inside * fade + glow * fade, inside * fade);
}
