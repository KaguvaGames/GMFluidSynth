// The notes on their way down, one flat bar each; and the sparks and beams (their half height is below 0)
attribute vec3 in_Position;
attribute vec3 in_Normal;           // half the width, half the height, how loud (0 to 1)
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;     // from the middle of the bar, in the same units
varying vec2 v_at;
varying vec3 v_half;
varying vec4 v_colour;
varying float v_z;
void main() {
    vec4 p = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_at = in_TextureCoord;
    v_half = in_Normal;
    v_colour = in_Colour;
    v_z = p.z;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}
