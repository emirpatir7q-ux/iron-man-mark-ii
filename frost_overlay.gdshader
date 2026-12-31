shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 base_color : source_color = vec4(0.76, 0.79, 0.84, 1.0);
uniform vec4 frost_color : source_color = vec4(0.84, 0.94, 1.0, 1.0);
uniform float frost_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    float n = fract(sin(dot(UV * 18.0, vec2(12.9898, 78.233))) * 43758.5453);
    float mask = smoothstep(1.0 - frost_amount, 1.0 - frost_amount + 0.25, n);
    ALBEDO = mix(base_color.rgb, frost_color.rgb, mask * frost_amount);
    METALLIC = mix(0.92, 0.22, frost_amount);
    ROUGHNESS = mix(0.18, 0.76, frost_amount);
}
