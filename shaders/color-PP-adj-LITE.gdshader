shader_type canvas_item;

// --- 1. GLOBAL SETTINGS ---
group_uniforms Global_Settings;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear, repeat_disable;
uniform bool invert_colors = false;
uniform bool invert_before_grading = false;

// --- 2. TONEMAPPING ---
group_uniforms Tonemapping;
uniform bool use_vibrance = false;
uniform float vibrance : hint_range(-1.0, 2.0) = 0.0;

group_uniforms Tonemapping.Hue;
uniform float hue : hint_range(0.0, 1.0) = 0.0;

group_uniforms Tonemapping.Saturation;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;

group_uniforms Tonemapping.Brightness;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;

group_uniforms Tonemapping.Contrast;
uniform float contrast : hint_range(0.0, 2.0) = 1.0;

group_uniforms Tonemapping.Exposure;
uniform float exposure : hint_range(-2.0, 2.0) = 0.0;

group_uniforms Tonemapping.Color_Temp;
uniform float color_temp : hint_range(-1.0, 1.0) = 0.0;

group_uniforms Tonemapping.Sin_City_Effect;
uniform bool use_sin_city_isolation = false;
uniform float sin_city_target_hue : hint_range(0.0, 1.0) = 0.0;
uniform float sin_city_tolerance : hint_range(0.0, 0.5) = 0.1;

group_uniforms Tonemapping.Dual_Tone;
uniform bool use_dual_tone = false;
uniform vec3 dual_tone_shadows : source_color = vec3(0.1, 0.1, 0.2);
uniform vec3 dual_tone_highlights : source_color = vec3(0.9, 0.8, 0.6);
uniform float dual_tone_intensity : hint_range(0.0, 1.0) = 1.0;

// --- 3. GRADIENT MAP ---
group_uniforms Gradient_Map;
uniform bool use_gradient_map = false;
uniform bool grad_before_tonemapping = true;
uniform sampler2D gradient_texture : source_color, filter_linear, repeat_disable;
uniform float grad_mix : hint_range(0.0, 1.0) = 1.0;
uniform int grad_blend_mode : hint_enum("Normal,Multiply,Screen,Overlay,Add,Subtract,Difference,Lighten,Darken,Hard Light") = 0;
uniform float grad_gamma : hint_range(0.1, 3.0) = 1.0;
uniform float grad_min_lum : hint_range(0.0, 1.0) = 0.0;
uniform float grad_max_lum : hint_range(0.0, 1.0) = 1.0;
uniform bool grad_invert = false;

group_uniforms Gradient_Map.Spatial_Controls;
uniform bool use_spatial_grad_mix = false;
uniform bool lock_spatial_aspect_ratio = false;
uniform int spatial_grad_type : hint_enum("Linear,Radial,Reflected") = 0;
uniform sampler2D grad_mix_mask : hint_default_white, filter_linear, repeat_enable;
uniform float grad_mix_scale : hint_range(0.1, 10.0) = 1.0;
uniform float grad_mix_rotation : hint_range(0.0, 360.0) = 0.0;
uniform vec2 grad_mix_center = vec2(0.5, 0.5);
uniform float grad_mix_smoothness : hint_range(0.0, 1.0) = 1.0;
uniform float grad_mix_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform bool grad_mix_invert = false;

// ==========================================
// FLAT VERTEX-TO-FRAGMENT VARYINGS
// ==========================================
varying flat vec2 v_grad_rot; // x: cos(grad_mix_rotation) | y: sin(grad_mix_rotation)
varying flat float v_exposure_mult;
varying flat vec3 v_temp_tint;

// ==========================================
// CONSTANTS & HELPER FUNCTIONS
// ==========================================
const vec3 LUM_COEFF = vec3(0.2126, 0.7152, 0.0722);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 rgb_to_hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1.0e-10)), d / (q.x + 1.0e-10), q.x);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec3 apply_blend_mode(vec3 base, vec3 blend, int mode) {
	switch (mode) {
		case 0: return blend;
		case 1: return base * blend;
		case 2: return base + blend - base * blend;
		case 3: return mix(2.0 * base * blend, 1.0 - 2.0 * (1.0 - base) * (1.0 - blend), step(0.5, base));
		case 4: return base + blend;
		case 5: return max(base - blend, vec3(0.0));
		case 6: return abs(base - blend);
		case 7: return max(base, blend);
		case 8: return min(base, blend);
		case 9: return mix(2.0 * base * blend, 1.0 - 2.0 * (1.0 - base) * (1.0 - blend), step(0.5, blend));
		default: return blend;
	}
}

// ==========================================
// VERTEX STAGE (SCREEN-CONSTANT PRECOMPUTATION)
// ==========================================
void vertex() {
	float r_grd = radians(grad_mix_rotation);
	v_grad_rot = vec2(cos(r_grd), sin(r_grd));
	v_exposure_mult = exp2(exposure);

	vec3 temp_col = mix(vec3(0.2, 0.6, 1.0), vec3(1.0, 0.6, 0.2), step(0.0, color_temp));
	v_temp_tint = mix(vec3(1.0), temp_col, abs(color_temp));
}

// ==========================================
// CORE RENDERING FUNCTIONS
// ==========================================
vec3 apply_gradient_map(vec3 col, vec2 uv, float aspect) {
	float lum = clamp(dot(col, LUM_COEFF) + (hash12(uv * 512.0) - 0.5) * 0.015, 0.0, 1.0);
	if (grad_gamma != 1.0) lum = pow(lum, grad_gamma);
	if (grad_invert) lum = 1.0 - lum;

	vec3 grad_color = texture(gradient_texture, vec2(lum, 0.0)).rgb;
	float threshold_mask = step(grad_min_lum, lum) * step(lum, grad_max_lum);

	float current_mix = grad_mix;
	if (use_spatial_grad_mix) {
		vec2 centered_uv = uv - grad_mix_center;
		if (lock_spatial_aspect_ratio) centered_uv.x *= aspect;

		vec2 rot_uv = centered_uv * grad_mix_scale;
		if (grad_mix_rotation != 0.0) {
			rot_uv = mat2(vec2(v_grad_rot.x, -v_grad_rot.y), vec2(v_grad_rot.y, v_grad_rot.x)) * rot_uv;
		}

		if (lock_spatial_aspect_ratio) rot_uv.x /= aspect;
		rot_uv += 0.5;

		float grad_coord = 0.0;
		switch (spatial_grad_type) {
			case 0: grad_coord = rot_uv.x; break;
			case 1: grad_coord = length(centered_uv) * grad_mix_scale; break;
			case 2: grad_coord = abs(rot_uv.x - 0.5) * 2.0; break;
		}

		grad_coord = fract(grad_coord - TIME * grad_mix_scroll_speed);
		if (grad_mix_invert) grad_coord = 1.0 - grad_coord;
		grad_coord = smoothstep(0.0, max(grad_mix_smoothness, 0.001), grad_coord);

		current_mix *= texture(grad_mix_mask, vec2(grad_coord, rot_uv.y)).r;
	}

	return mix(col, apply_blend_mode(col, grad_color, grad_blend_mode), current_mix * threshold_mask);
}

vec3 apply_tonemapping(vec3 col) {
	if (invert_colors && invert_before_grading) col = 1.0 - col;

	if (use_dual_tone) {
		float lum = clamp(dot(col, LUM_COEFF), 0.0, 1.0);
		vec3 dual_mapped = mix(dual_tone_shadows, dual_tone_highlights, lum);
		col = mix(col, dual_mapped, dual_tone_intensity);
	}

	if (hue != 0.0 || saturation != 1.0 || use_sin_city_isolation) {
		vec3 hsv = rgb_to_hsv(col);

		if (hue != 0.0) {
			hsv.x = fract(hsv.x + hue);
		}

		if (use_sin_city_isolation) {
			float h_diff = abs(hsv.x - sin_city_target_hue);
			h_diff = min(h_diff, 1.0 - h_diff);
			float iso = smoothstep(sin_city_tolerance, sin_city_tolerance + 0.05, h_diff);
			hsv.y = mix(hsv.y, 0.0, iso);
		}

		if (saturation != 1.0) {
			hsv.y *= saturation;
		}

		col = hsv_to_rgb(hsv);
	}

	if (use_vibrance) {
		float max_c = max(max(col.r, col.g), col.b);
		float min_c = min(min(col.r, col.g), col.b);
		float current_lum = dot(col, LUM_COEFF);
		col = mix(vec3(current_lum), col, 1.0 + (vibrance * (1.0 - (max_c - min_c))));
	}

	if (brightness != 1.0) col *= brightness;
	if (contrast != 1.0) col = (col - 0.5) * contrast + 0.5;
	if (exposure != 0.0) col *= v_exposure_mult;
	if (color_temp != 0.0) col *= v_temp_tint;

	return col;
}

// ==========================================
// MAIN FRAGMENT ROOT
// ==========================================
void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 col = texture(screen_texture, uv).rgb;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

	if (use_gradient_map && grad_before_tonemapping) col = apply_gradient_map(col, uv, aspect);
	col = apply_tonemapping(col);
	if (use_gradient_map && !grad_before_tonemapping) col = apply_gradient_map(col, uv, aspect);

	if (invert_colors && !invert_before_grading) col = 1.0 - col;

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}