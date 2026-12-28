// The piano: 88 keys and the black wood around them. The keys that are held sink
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;           // its colour, and how much it mirrors
attribute vec2 in_TextureCoord;     // which key (0 to 87, below 0: none); 1 for a black one
varying vec3 v_place;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_key;                 // how far down (below 0: the left hand), white or black, -
uniform vec4 u_keys[22];
void main() {
    vec3 p = in_Position;
    float down = 0.0;
    if (in_TextureCoord.x > -0.5) {
        float k = floor(in_TextureCoord.x + 0.5);
        vec4 four = u_keys[int(floor(k / 4.0))];
        float i = k - 4.0 * floor(k / 4.0);
        down = i < 0.5 ? four.x : (i < 1.5 ? four.y : (i < 2.5 ? four.z : four.w));
        p.z -= abs(down) * 0.40 * (1.0 - p.y / 8.0);
    }
    v_place = p;
    v_normal = in_Normal;
    v_colour = in_Colour;
    v_key = vec3(down, in_TextureCoord.y, 0.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
}
