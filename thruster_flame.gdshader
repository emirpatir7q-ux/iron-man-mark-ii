shader_type spatial;
render_mode blend_add, unshaded, cull_disabled;

uniform vec4 core_color : source_color = vec4(0.35, 0.85, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 5.0) = 2.5;

void fragment() {
    float flicker = 0.8 + 0.2 * sin(TIME * 28.0 + UV.y * 12.0);
    float fade = 1.0 - UV.y;
    ALBEDO = core_color.rgb * intensity * flicker;
    ALPHA = clamp(fade * flicker, 0.0, 1.0);
}
