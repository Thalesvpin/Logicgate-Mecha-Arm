shader_type canvas_item;

// ==========================================
// COMPILE-TIME FEATURE STRIPPING (LOW-END SHIPPING BUILDS)
// Set any unused module to 0 before exporting to strip its code and reduce GPU register usage.
// ==========================================
#define ENABLE_COLOR_GRADING 1
#define ENABLE_GRADIENT_MAP 1
#define ENABLE_BLURS_AND_OPTICS 1
#define ENABLE_CHROMATIC_ABERRATION 1
#define ENABLE_STYLIZATION 1
#define ENABLE_OVERLAYS 1
#define ENABLE_DEBUG_TOOLS 1

// --- 1. GLOBAL SETTINGS & UV MANIPULATION ---
group_uniforms Global_Settings;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform bool invert_colors = false;
uniform bool invert_before_grading = false;

group_uniforms Global_Settings.UV_Manipulation;
uniform bool use_pixel_art_snap = false;
uniform bool use_resolution_downscale = false;
uniform float downscale_factor : hint_range(1.0, 16.0, 1.0) = 4.0;
uniform bool use_frosted_glass = false;
uniform float frosted_glass_intensity : hint_range(0.0, 0.1) = 0.01;
uniform bool lock_spatial_aspect_ratio = false;

group_uniforms Global_Settings.Packed_Spatial_Masks;
uniform bool use_packed_spatial_masks = false;
// R: Blur | G: Chromatic Aberration | B: Exposure | A: Saturation
uniform sampler2D packed_spatial_mask_1 : hint_default_white, filter_linear, repeat_enable;
// R: Hue | G: Brightness | B: Contrast | A: Color Temp
uniform sampler2D packed_spatial_mask_2 : hint_default_white, filter_linear, repeat_enable;

// --- 2. ADVANCED COLOR GRADING ---
group_uniforms Advanced_Color_Grading;
uniform bool use_channel_mixer = false;
uniform vec3 channel_mixer_r = vec3(1.0, 0.0, 0.0);
uniform vec3 channel_mixer_g = vec3(0.0, 1.0, 0.0);
uniform vec3 channel_mixer_b = vec3(0.0, 0.0, 1.0);

group_uniforms Advanced_Color_Grading.Levels_And_CDL;
uniform bool use_levels_and_cdl = false;
uniform float black_point : hint_range(0.0, 1.0) = 0.0;
uniform float white_point : hint_range(0.0, 1.0) = 1.0;
uniform vec3 lift = vec3(0.0);
uniform vec3 gamma = vec3(1.0);
uniform vec3 gain = vec3(1.0);

// --- 3. TONEMAPPING ---
group_uniforms Tonemapping;
uniform bool use_vibrance = false;
uniform float vibrance : hint_range(-1.0, 2.0) = 0.0;

// HUE
group_uniforms Tonemapping.Hue;
uniform float hue : hint_range(0.0, 1.0) = 0.0;
group_uniforms Tonemapping.Hue.Spatial_Mask;
uniform bool hue_spatial_enable = false;
uniform sampler2D hue_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float hue_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float hue_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool hue_spatial_invert = false;

// SATURATION
group_uniforms Tonemapping.Saturation;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;
group_uniforms Tonemapping.Saturation.Spatial_Mask;
uniform bool saturation_spatial_enable = false;
uniform sampler2D saturation_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float saturation_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float saturation_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool saturation_spatial_invert = false;

// BRIGHTNESS
group_uniforms Tonemapping.Brightness;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;
group_uniforms Tonemapping.Brightness.Spatial_Mask;
uniform bool brightness_spatial_enable = false;
uniform sampler2D brightness_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float brightness_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float brightness_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool brightness_spatial_invert = false;

// CONTRAST
group_uniforms Tonemapping.Contrast;
uniform float contrast : hint_range(0.0, 2.0) = 1.0;
group_uniforms Tonemapping.Contrast.Spatial_Mask;
uniform bool contrast_spatial_enable = false;
uniform sampler2D contrast_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float contrast_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float contrast_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool contrast_spatial_invert = false;

// EXPOSURE
group_uniforms Tonemapping.Exposure;
uniform float exposure : hint_range(-2.0, 2.0) = 0.0;
group_uniforms Tonemapping.Exposure.Spatial_Mask;
uniform bool exposure_spatial_enable = false;
uniform sampler2D exposure_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float exposure_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float exposure_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool exposure_spatial_invert = false;

// COLOR TEMP
group_uniforms Tonemapping.Color_Temp;
uniform float color_temp : hint_range(-1.0, 1.0) = 0.0;
group_uniforms Tonemapping.Color_Temp.Spatial_Mask;
uniform bool color_temp_spatial_enable = false;
uniform sampler2D color_temp_spatial_mask : hint_default_white, filter_linear, repeat_enable;
uniform float color_temp_spatial_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float color_temp_spatial_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool color_temp_spatial_invert = false;

// SIN CITY EFFECT
group_uniforms Tonemapping.Sin_City_Effect;
uniform bool use_sin_city_isolation = false;
uniform float sin_city_target_hue : hint_range(0.0, 1.0) = 0.0;
uniform float sin_city_tolerance : hint_range(0.0, 0.5) = 0.1;

// DUAL TONE (SEPIA)
group_uniforms Tonemapping.Dual_Tone;
uniform bool use_dual_tone = false;
uniform vec3 dual_tone_shadows : source_color = vec3(0.1, 0.1, 0.2);
uniform vec3 dual_tone_highlights : source_color = vec3(0.9, 0.8, 0.6);
uniform float dual_tone_intensity : hint_range(0.0, 1.0) = 1.0;

// --- 4. GRADIENT MAP ---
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
uniform int spatial_grad_type : hint_enum("Linear,Radial,Reflected") = 0;
uniform sampler2D grad_mix_mask : hint_default_white, filter_linear, repeat_enable;
uniform float grad_mix_scale : hint_range(0.1, 10.0) = 1.0;
uniform float grad_mix_rotation : hint_range(0.0, 360.0) = 0.0;
uniform vec2 grad_mix_center = vec2(0.5, 0.5);
uniform float grad_mix_smoothness : hint_range(0.0, 1.0) = 1.0;
uniform float grad_mix_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform bool grad_mix_invert = false;

// --- 5. COLOR BLINDNESS ---
group_uniforms Color_Blindness;
uniform int color_blindness_mode : hint_enum("Off,Protanopia,Deuteranopia,Tritanopia") = 0;

// --- 6. BLURS & OPTICS ---
group_uniforms Blurs_And_Optics;
uniform sampler2D blur_mask : hint_default_white, filter_linear, repeat_enable;
uniform float blur_mask_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float blur_mask_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool blur_mask_invert = false;

uniform bool use_gaussian_blur = false;
uniform float gaussian_blur_intensity : hint_range(0.0, 5.0) = 0.0;

uniform int blur_samples : hint_range(2, 32) = 8;
uniform bool use_blur_smoothing = false;
uniform int blur_smoothing_mode : hint_enum("Sandy Jitter,Soft Jitter") = 0;
uniform float blur_smoothing_intensity : hint_range(0.0, 1.0) = 0.5;

uniform bool use_radial_blur = false;
uniform float radial_blur_intensity : hint_range(0.0, 1.0) = 0.05;
uniform vec2 radial_blur_center = vec2(0.5, 0.5);

uniform bool use_directional_blur = false;
uniform float dir_blur_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float dir_blur_angle : hint_range(0.0, 360.0) = 0.0;

group_uniforms Blurs_And_Optics.Anamorphic_Flare;
uniform bool use_anamorphic_flare = false;
uniform float anamorphic_intensity : hint_range(0.0, 2.0) = 1.0;
uniform float anamorphic_threshold : hint_range(0.0, 1.0) = 0.8;
uniform float anamorphic_spread : hint_range(0.0, 0.1) = 0.02;
uniform vec3 anamorphic_color : source_color = vec3(0.2, 0.5, 1.0);
uniform int anamorphic_samples : hint_range(4, 32) = 16;

// --- 7. CHROMATIC ABERRATION ---
group_uniforms Chromatic_Aberration;
uniform bool use_chromatic_aberration = false;
group_uniforms Chromatic_Aberration.Spatial_Mask;
uniform sampler2D ca_mask : hint_default_white, filter_linear, repeat_enable;
uniform float ca_mask_scroll_speed : hint_range(-2.0, 2.0) = 0.0;
uniform float ca_mask_rotation : hint_range(0.0, 360.0) = 0.0;
uniform bool ca_mask_invert = false;

group_uniforms Chromatic_Aberration;
uniform int ca_type : hint_enum("Linear,Radial,Reflected") = 0;
uniform float chromatic_aberration : hint_range(0.0, 1.0) = 0.02;
uniform float ca_angle : hint_range(0.0, 360.0) = 0.0;
uniform vec2 ca_center = vec2(0.5, 0.5);

uniform bool use_5tap_ca = false;
uniform vec3 ca_color_1 : source_color = vec3(1.0, 0.0, 0.0);
uniform vec3 ca_color_inter_1 : source_color = vec3(0.5, 0.5, 0.0);
uniform vec3 ca_color_2 : source_color = vec3(0.0, 1.0, 0.0);
uniform vec3 ca_color_inter_2 : source_color = vec3(0.0, 0.5, 0.5);
uniform vec3 ca_color_3 : source_color = vec3(0.0, 0.0, 1.0);

// --- 8. VIGNETTE ---
group_uniforms Vignette;
uniform bool use_vignette = false;
// RGB controls vignette tint; Alpha channel controls spatial opacity mask
uniform sampler2D vignette_gradient : hint_default_white, source_color, filter_linear, repeat_disable;
uniform int vignette_blend_mode : hint_enum("Normal,Multiply,Screen,Overlay,Add,Subtract,Difference,Lighten,Darken,Hard Light") = 0;
uniform float vignette_scale : hint_range(0.1, 3.0) = 1.0;
uniform float vignette_master_opacity : hint_range(0.0, 1.0) = 1.0;

// --- 9. STYLIZATION ---
group_uniforms Stylization;
uniform bool use_color_quantization = false;
uniform float color_quantization_steps : hint_range(1.0, 256.0) = 8.0;

uniform bool use_halftone = false;
uniform float halftone_size : hint_range(1.0, 50.0) = 4.0;
uniform float halftone_angle : hint_range(0.0, 360.0) = 45.0;
uniform float halftone_smoothness : hint_range(0.0, 1.0) = 0.1;
uniform vec3 halftone_dot_color : source_color = vec3(0.0);
uniform vec3 halftone_bg_color : source_color = vec3(1.0);
uniform float halftone_opacity : hint_range(0.0, 1.0) = 1.0;

uniform bool use_dithering = false;
uniform float dither_size : hint_range(1.0, 10.0) = 1.0;
uniform vec3 dither_color_1 : source_color = vec3(0.0);
uniform vec3 dither_color_2 : source_color = vec3(1.0);
uniform float dither_opacity : hint_range(0.0, 1.0) = 1.0;

// --- 10. OVERLAYS ---
group_uniforms Overlays;
uniform bool use_film_grain = false;
uniform float film_grain_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float film_grain_size : hint_range(0.1, 30.0) = 1.0;
uniform float film_grain_speed : hint_range(1.0, 60.0) = 24.0;
uniform bool film_grain_colored = false;

uniform bool use_lens_dirt = false;
uniform sampler2D lens_dirt_texture : hint_default_black, source_color, filter_linear, repeat_disable;
uniform float lens_dirt_intensity : hint_range(0.0, 2.0) = 0.0;
uniform float lens_dirt_threshold : hint_range(0.0, 1.0) = 0.5;

// --- 11. DEBUGGING & WORKFLOW ---
group_uniforms Debugging_And_Workflow;
uniform bool split_screen_preview = false;
uniform float split_screen_x : hint_range(0.0, 1.0) = 0.5;

uniform int mask_debug_mode : hint_enum("Off,Blur Mask,Hue Mask,Sat Mask,Bright Mask,Contrast Mask,Exp Mask,Temp Mask,Grad Mix Mask,CA Mask") = 0;
uniform bool show_luminance_heatmap = false;
uniform int channel_isolation : hint_enum("Full RGB,Red Only,Green Only,Blue Only") = 0;

// ==========================================
// FLAT VERTEX-TO-FRAGMENT VARYINGS
// ==========================================
varying flat vec4 v_rot_1; // xy: hue cos/sin | zw: sat cos/sin
varying flat vec4 v_rot_2; // xy: bri cos/sin | zw: con cos/sin
varying flat vec4 v_rot_3; // xy: exp cos/sin | zw: temp cos/sin
varying flat vec4 v_rot_4; // xy: grad_mix cos/sin | zw: ca_mask cos/sin
varying flat vec4 v_rot_5; // xy: blur_mask cos/sin | zw: ca_angle cos/sin
varying flat vec4 v_rot_6; // xy: dir_blur cos/sin | zw: halftone cos/sin
varying flat vec4 v_scalars; // x: exp2(exposure) | y: grain_tick | z: inv_blur_samples | w: inv_half_anamorphic
varying flat vec3 v_temp_tint;
varying flat vec3 v_ca_norm_3tap;
varying flat vec3 v_ca_norm_5tap;

// ==========================================
// CONSTANTS & HELPER FUNCTIONS
// ==========================================

const vec3 LUM_COEFF = vec3(0.2126, 0.7152, 0.0722);

const mat4 BAYER_MATRIX = mat4(
	vec4(0.0, 12.0, 3.0, 15.0) / 16.0,
	vec4(8.0, 4.0, 11.0, 7.0) / 16.0,
	vec4(2.0, 14.0, 1.0, 13.0) / 16.0,
	vec4(10.0, 6.0, 9.0, 5.0) / 16.0
);

const mat3 CB_PROTANOPIA = mat3(vec3(0.56667, 0.55833, 0.0), vec3(0.43333, 0.44167, 0.24167), vec3(0.0, 0.0, 0.75833));
const mat3 CB_DEUTERANOPIA = mat3(vec3(0.625, 0.7, 0.0), vec3(0.375, 0.3, 0.3), vec3(0.0, 0.0, 0.7));
const mat3 CB_TRITANOPIA = mat3(vec3(0.95, 0.0, 0.0), vec3(0.05, 0.43333, 0.475), vec3(0.0, 0.56667, 0.525));

// Sine-free arithmetic hash: faster on mobile GPUs & immune to TIME precision loss
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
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

vec2 transform_mask_uv(vec2 uv, float scroll_speed, float rot_degrees, vec2 rot_cs, float aspect, bool lock) {
	vec2 transformed_uv = uv - 0.5;
	if (rot_degrees != 0.0) {
		if (lock) transformed_uv.x *= aspect;
		transformed_uv = mat2(vec2(rot_cs.x, -rot_cs.y), vec2(rot_cs.y, rot_cs.x)) * transformed_uv;
		if (lock) transformed_uv.x /= aspect;
	}
	transformed_uv += 0.5;
	transformed_uv.x -= TIME * scroll_speed;
	return transformed_uv;
}

float get_spatial_mask(sampler2D individual_tex, int packed_bank, int packed_channel, vec2 uv, float scroll_speed, float rot_degrees, vec2 rot_cs, bool invert, float aspect, bool lock) {
	vec2 m_uv = transform_mask_uv(uv, scroll_speed, rot_degrees, rot_cs, aspect, lock);
	float m = 0.0;
	if (use_packed_spatial_masks) {
		vec4 s = (packed_bank == 0) ? texture(packed_spatial_mask_1, m_uv) : texture(packed_spatial_mask_2, m_uv);
		switch (packed_channel) {
			case 0: m = s.r; break;
			case 1: m = s.g; break;
			case 2: m = s.b; break;
			case 3: m = s.a; break;
		}
	} else {
		m = texture(individual_tex, m_uv).r;
	}
	return invert ? 1.0 - m : m;
}

// ==========================================
// VERTEX STAGE (SCREEN-CONSTANT PRECOMPUTATION)
// ==========================================
void vertex() {
	float r_hue = radians(hue_spatial_rotation);
	float r_sat = radians(saturation_spatial_rotation);
	float r_bri = radians(brightness_spatial_rotation);
	float r_con = radians(contrast_spatial_rotation);
	float r_exp = radians(exposure_spatial_rotation);
	float r_tmp = radians(color_temp_spatial_rotation);
	float r_grd = radians(grad_mix_rotation);
	float r_cam = radians(ca_mask_rotation);
	float r_blm = radians(blur_mask_rotation);
	float r_ca = radians(ca_angle);
	float r_dir = radians(dir_blur_angle);
	float r_hal = radians(halftone_angle);

	v_rot_1 = vec4(cos(r_hue), sin(r_hue), cos(r_sat), sin(r_sat));
	v_rot_2 = vec4(cos(r_bri), sin(r_bri), cos(r_con), sin(r_con));
	v_rot_3 = vec4(cos(r_exp), sin(r_exp), cos(r_tmp), sin(r_tmp));
	v_rot_4 = vec4(cos(r_grd), sin(r_grd), cos(r_cam), sin(r_cam));
	v_rot_5 = vec4(cos(r_blm), sin(r_blm), cos(r_ca), sin(r_ca));
	v_rot_6 = vec4(cos(r_dir), sin(r_dir), cos(r_hal), sin(r_hal));

	int half_anamorphic = max(1, anamorphic_samples / 2);
	v_scalars = vec4(
		exp2(exposure),
		floor(TIME * film_grain_speed),
		1.0 / float(blur_samples),
		1.0 / float(half_anamorphic)
	);

	vec3 temp_col = mix(vec3(0.2, 0.6, 1.0), vec3(1.0, 0.6, 0.2), step(0.0, color_temp));
	v_temp_tint = mix(vec3(1.0), temp_col, abs(color_temp));

	v_ca_norm_3tap = 1.0 / max(ca_color_1 + ca_color_2 + ca_color_3, vec3(0.0001));
	v_ca_norm_5tap = 1.0 / max(ca_color_1 + ca_color_inter_1 + ca_color_2 + ca_color_inter_2 + ca_color_3, vec3(0.0001));
}

// ==========================================
// CORE RENDERING FUNCTIONS
// ==========================================

vec3 apply_gradient_map(vec3 col, vec2 uv, float aspect) {
#if ENABLE_GRADIENT_MAP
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
			rot_uv = mat2(vec2(v_rot_4.x, -v_rot_4.y), vec2(v_rot_4.y, v_rot_4.x)) * rot_uv;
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
#else
	return col;
#endif
}

vec3 apply_tonemapping(vec3 col, vec2 uv, float aspect) {
	if (invert_colors && invert_before_grading) col = 1.0 - col;

#if ENABLE_COLOR_GRADING
	if (use_levels_and_cdl) {
		col = max((col - black_point) / max(white_point - black_point, 0.0001), vec3(0.0));
		col = max(col * gain + lift, vec3(0.0));
		if (gamma != vec3(1.0)) col = pow(col, gamma);
	}

	if (use_channel_mixer) {
		col = mat3(channel_mixer_r, channel_mixer_g, channel_mixer_b) * col;
	}

	if (use_dual_tone) {
		float lum = clamp(dot(col, LUM_COEFF), 0.0, 1.0);
		vec3 dual_mapped = mix(dual_tone_shadows, dual_tone_highlights, lum);
		col = mix(col, dual_mapped, dual_tone_intensity);
	}
#endif

	if (hue != 0.0 || saturation != 1.0 || use_sin_city_isolation) {
		vec3 hsv = rgb_to_hsv(col);

		if (hue != 0.0) {
			float target_hue = fract(hsv.x + hue);
			float m = hue_spatial_enable ? get_spatial_mask(hue_spatial_mask, 1, 0, uv, hue_spatial_scroll_speed, hue_spatial_rotation, v_rot_1.xy, hue_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
			hsv.x = mix(hsv.x, target_hue, m);
		}

#if ENABLE_COLOR_GRADING
		if (use_sin_city_isolation) {
			float h_diff = abs(hsv.x - sin_city_target_hue);
			h_diff = min(h_diff, 1.0 - h_diff);
			float iso = smoothstep(sin_city_tolerance, sin_city_tolerance + 0.05, h_diff);
			hsv.y = mix(hsv.y, 0.0, iso);
		}
#endif

		if (saturation != 1.0) {
			float target_sat = hsv.y * saturation;
			float m = saturation_spatial_enable ? get_spatial_mask(saturation_spatial_mask, 0, 3, uv, saturation_spatial_scroll_speed, saturation_spatial_rotation, v_rot_1.zw, saturation_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
			hsv.y = mix(hsv.y, target_sat, m);
		}

		col = hsv_to_rgb(hsv);
	}

#if ENABLE_COLOR_GRADING
	if (use_vibrance) {
		float max_c = max(max(col.r, col.g), col.b);
		float min_c = min(min(col.r, col.g), col.b);
		float current_lum = dot(col, LUM_COEFF);
		col = mix(vec3(current_lum), col, 1.0 + (vibrance * (1.0 - (max_c - min_c))));
	}
#endif

	if (brightness != 1.0) {
		float m = brightness_spatial_enable ? get_spatial_mask(brightness_spatial_mask, 1, 1, uv, brightness_spatial_scroll_speed, brightness_spatial_rotation, v_rot_2.xy, brightness_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
		col = mix(col, col * brightness, m);
	}

	if (contrast != 1.0) {
		vec3 target_col = (col - 0.5) * contrast + 0.5;
		float m = contrast_spatial_enable ? get_spatial_mask(contrast_spatial_mask, 1, 2, uv, contrast_spatial_scroll_speed, contrast_spatial_rotation, v_rot_2.zw, contrast_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
		col = mix(col, target_col, m);
	}

	if (exposure != 0.0) {
		float m = exposure_spatial_enable ? get_spatial_mask(exposure_spatial_mask, 0, 2, uv, exposure_spatial_scroll_speed, exposure_spatial_rotation, v_rot_3.xy, exposure_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
		col *= mix(1.0, v_scalars.x, m);
	}

	if (color_temp != 0.0) {
		vec3 target_col = col * v_temp_tint;
		float m = color_temp_spatial_enable ? get_spatial_mask(color_temp_spatial_mask, 1, 3, uv, color_temp_spatial_scroll_speed, color_temp_spatial_rotation, v_rot_3.zw, color_temp_spatial_invert, aspect, lock_spatial_aspect_ratio) : 1.0;
		col = mix(col, target_col, m);
	}

	return col;
}

vec3 sample_blurred_screen(vec2 uv, float mipmap_blur, float blur_mask_val, vec2 screen_pixel_size) {
#if ENABLE_BLURS_AND_OPTICS
	float r_int = use_radial_blur ? (radial_blur_intensity * blur_mask_val) : 0.0;
	float d_int = use_directional_blur ? (dir_blur_intensity * blur_mask_val) : 0.0;

	if (r_int > 0.0 || d_int > 0.0) {
		vec3 out_col = vec3(0.0);
		vec2 d_vec = (d_int > 0.0) ? (v_rot_6.xy * d_int) : vec2(0.0);
		vec2 r_offset = (uv - radial_blur_center) * r_int;

		float actual_mip = mipmap_blur;
		float jitter = 0.0;
		if (use_blur_smoothing) {
			jitter = hash12(uv * 512.0) * blur_smoothing_intensity;
			if (blur_smoothing_mode == 1) actual_mip += 1.5;
		}

		vec2 step_suv = (r_offset + d_vec) * v_scalars.z;
		vec2 suv = (uv - d_vec * 0.5) + step_suv * jitter;

		for (int i = 0; i < blur_samples; i++) {
			out_col += textureLod(screen_texture, suv, actual_mip).rgb;
			suv += step_suv;
		}
		return out_col * v_scalars.z;
	}

	// Renderer-safe Gaussian blur: uses mipmap LOD plus a lightweight 4-tap tent fallback
	// so it still blurs cleanly on low-end Compatibility renderers without mipmaps.
	if (mipmap_blur > 0.0) {
		vec2 tent = screen_pixel_size * (mipmap_blur * 1.25);
		vec3 g = textureLod(screen_texture, uv + vec2(-tent.x, -tent.y), mipmap_blur).rgb;
		g += textureLod(screen_texture, uv + vec2(tent.x, -tent.y), mipmap_blur).rgb;
		g += textureLod(screen_texture, uv + vec2(-tent.x, tent.y), mipmap_blur).rgb;
		g += textureLod(screen_texture, uv + vec2(tent.x, tent.y), mipmap_blur).rgb;
		return g * 0.25;
	}
#endif
	return textureLod(screen_texture, uv, 0.0).rgb;
}

vec3 apply_anamorphic_flare(vec3 col, vec2 uv, float mipmap_blur) {
#if ENABLE_BLURS_AND_OPTICS
	if (use_anamorphic_flare && anamorphic_intensity > 0.0) {
		vec3 flare_col = vec3(0.0);
		int half_samples = max(1, anamorphic_samples / 2);
		vec2 step_a = vec2(anamorphic_spread * v_scalars.w, 0.0);
		vec2 suv = uv + step_a * (float(-half_samples) + 0.5);

		// Bilinear half-tap sampling halves texture reads while keeping smooth streak falloff
		for (int i = -half_samples; i < half_samples; i++) {
			vec3 s = textureLod(screen_texture, suv, mipmap_blur).rgb;
			flare_col += s * step(anamorphic_threshold, dot(s, LUM_COEFF));
			suv += step_a;
		}
		col += flare_col * (v_scalars.w * anamorphic_intensity) * anamorphic_color;
	}
#endif
	return col;
}

vec3 apply_overlays(vec3 col, vec2 uv, vec2 screen_pixel_size) {
#if ENABLE_STYLIZATION
	if (use_color_quantization) {
		col = floor(col * color_quantization_steps) / color_quantization_steps;
	}

	bool need_halftone = use_halftone && halftone_opacity > 0.0;
	bool need_dither = use_dithering && dither_opacity > 0.0;
	float current_lum = (need_halftone || need_dither) ? dot(col, LUM_COEFF) : 0.0;

	if (need_halftone) {
		vec2 grid_uv = uv / (screen_pixel_size * halftone_size);
		if (halftone_angle != 0.0) {
			grid_uv = mat2(vec2(v_rot_6.z, -v_rot_6.w), vec2(v_rot_6.w, v_rot_6.z)) * grid_uv;
		}

		float dist = length(fract(grid_uv) - 0.5);
		float radius = (1.0 - current_lum) * 0.707;
		float circle = smoothstep(radius - halftone_smoothness, radius + halftone_smoothness, dist);

		col = mix(col, mix(halftone_dot_color, halftone_bg_color, circle), halftone_opacity);
		if (need_dither) current_lum = dot(col, LUM_COEFF);
	}

	if (need_dither) {
		vec2 dith_pos = uv / (screen_pixel_size * dither_size);
		ivec2 b = ivec2(floor(dith_pos)) & ivec2(3);
		col = mix(col, mix(dither_color_1, dither_color_2, step(BAYER_MATRIX[b.x][b.y], current_lum)), dither_opacity);
	}
#endif

	if (use_vignette && vignette_master_opacity > 0.0) {
		vec2 centered_uv = uv - 0.5;
		float vig_uv = clamp(dot(centered_uv, centered_uv) * vignette_scale, 0.0, 1.0);
		vec4 vig_sample = texture(vignette_gradient, vec2(vig_uv, 0.0));
		float vig_alpha = vig_sample.a * vignette_master_opacity;
		col = mix(col, apply_blend_mode(col, vig_sample.rgb, vignette_blend_mode), vig_alpha);
	}

#if ENABLE_OVERLAYS
	if (use_lens_dirt && lens_dirt_intensity > 0.0) {
		float dirt_lum = dot(col, LUM_COEFF);
		vec3 dirt = texture(lens_dirt_texture, uv).rgb;
		col += dirt * smoothstep(lens_dirt_threshold, 1.0, dirt_lum) * lens_dirt_intensity;
	}

	if (use_film_grain && film_grain_intensity > 0.0) {
		vec2 grain_uv = uv / (screen_pixel_size * (film_grain_size * 10.0));
		float t = v_scalars.y;

		vec3 grain = vec3(hash12(grain_uv + vec2(t, t * 0.7)));
		if (film_grain_colored) {
			vec2 g_gb = hash22(grain_uv + vec2(t + 1.5, t * 1.3));
			grain.gb = g_gb;
		}
		col += (grain - 0.5) * film_grain_intensity * 0.4;
	}
#endif

	if (invert_colors && !invert_before_grading) col = 1.0 - col;

	switch (color_blindness_mode) {
		case 1: col = CB_PROTANOPIA * col; break;
		case 2: col = CB_DEUTERANOPIA * col; break;
		case 3: col = CB_TRITANOPIA * col; break;
	}

	return col;
}

vec3 apply_final_diagnostics(vec3 col) {
#if ENABLE_DEBUG_TOOLS
	if (show_luminance_heatmap) {
		float final_lum = dot(col, LUM_COEFF);
		col = vec3(
			clamp((final_lum - 0.5) * 2.0, 0.0, 1.0),
			1.0 - abs(final_lum - 0.5) * 2.0,
			clamp((0.5 - final_lum) * 2.0, 0.0, 1.0)
		);
	}

	switch (channel_isolation) {
		case 1: col = vec3(col.r, 0.0, 0.0); break;
		case 2: col = vec3(0.0, col.g, 0.0); break;
		case 3: col = vec3(0.0, 0.0, col.b); break;
	}
#endif
	return col;
}

// ==========================================
// MAIN FRAGMENT ROOT
// ==========================================
void fragment() {
#if ENABLE_DEBUG_TOOLS
	if (split_screen_preview && SCREEN_UV.x > split_screen_x) {
		COLOR = vec4(texture(screen_texture, SCREEN_UV).rgb, 1.0);
	} else {
#endif
		vec2 uv = SCREEN_UV;
		float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

		if (use_resolution_downscale) {
			vec2 blocks = 1.0 / (SCREEN_PIXEL_SIZE * downscale_factor);
			uv = (floor(uv * blocks) + 0.5) / blocks;
		} else if (use_pixel_art_snap) {
			uv = (floor(uv / SCREEN_PIXEL_SIZE) + 0.5) * SCREEN_PIXEL_SIZE;
		}

		if (use_frosted_glass && frosted_glass_intensity > 0.0) {
			vec2 frost_noise = hash22(uv * 100.0 + TIME);
			uv += (frost_noise - 0.5) * frosted_glass_intensity;
		}

#if ENABLE_DEBUG_TOOLS
		if (mask_debug_mode != 0) {
			float m = 0.0;
			switch (mask_debug_mode) {
				case 1: m = get_spatial_mask(blur_mask, 0, 0, uv, blur_mask_scroll_speed, blur_mask_rotation, v_rot_5.xy, blur_mask_invert, aspect, lock_spatial_aspect_ratio); break;
				case 2: m = get_spatial_mask(hue_spatial_mask, 1, 0, uv, hue_spatial_scroll_speed, hue_spatial_rotation, v_rot_1.xy, hue_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 3: m = get_spatial_mask(saturation_spatial_mask, 0, 3, uv, saturation_spatial_scroll_speed, saturation_spatial_rotation, v_rot_1.zw, saturation_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 4: m = get_spatial_mask(brightness_spatial_mask, 1, 1, uv, brightness_spatial_scroll_speed, brightness_spatial_rotation, v_rot_2.xy, brightness_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 5: m = get_spatial_mask(contrast_spatial_mask, 1, 2, uv, contrast_spatial_scroll_speed, contrast_spatial_rotation, v_rot_2.zw, contrast_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 6: m = get_spatial_mask(exposure_spatial_mask, 0, 2, uv, exposure_spatial_scroll_speed, exposure_spatial_rotation, v_rot_3.xy, exposure_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 7: m = get_spatial_mask(color_temp_spatial_mask, 1, 3, uv, color_temp_spatial_scroll_speed, color_temp_spatial_rotation, v_rot_3.zw, color_temp_spatial_invert, aspect, lock_spatial_aspect_ratio); break;
				case 8: m = get_spatial_mask(grad_mix_mask, 0, 0, uv, grad_mix_scroll_speed, grad_mix_rotation, v_rot_4.xy, grad_mix_invert, aspect, lock_spatial_aspect_ratio); break;
				case 9: m = get_spatial_mask(ca_mask, 0, 1, uv, ca_mask_scroll_speed, ca_mask_rotation, v_rot_4.zw, ca_mask_invert, aspect, lock_spatial_aspect_ratio); break;
			}
			COLOR = vec4(apply_final_diagnostics(vec3(m)), 1.0);
		} else {
#endif
			float blur_mask_val = 1.0;
			float actual_blur = 0.0;
#if ENABLE_BLURS_AND_OPTICS
			if (use_gaussian_blur || use_radial_blur || use_directional_blur) {
				blur_mask_val = get_spatial_mask(blur_mask, 0, 0, uv, blur_mask_scroll_speed, blur_mask_rotation, v_rot_5.xy, blur_mask_invert, aspect, lock_spatial_aspect_ratio);
			}
			actual_blur = use_gaussian_blur ? (gaussian_blur_intensity * blur_mask_val) : 0.0;
#endif
			vec3 base_col = sample_blurred_screen(uv, actual_blur, blur_mask_val, SCREEN_PIXEL_SIZE);

#if ENABLE_CHROMATIC_ABERRATION
			if (use_chromatic_aberration) {
				float ca_m = get_spatial_mask(ca_mask, 0, 1, uv, ca_mask_scroll_speed, ca_mask_rotation, v_rot_4.zw, ca_mask_invert, aspect, lock_spatial_aspect_ratio);
				vec2 ca_offset = vec2(0.0);

				switch (ca_type) {
					case 0: ca_offset = v_rot_5.zw * (chromatic_aberration * ca_m); break;
					case 1: ca_offset = (uv - ca_center) * (chromatic_aberration * ca_m); break;
					case 2: ca_offset = reflect(uv - ca_center, v_rot_5.zw) * (chromatic_aberration * ca_m); break;
				}

				if (dot(ca_offset, ca_offset) > 1e-10) {
					vec3 c1 = sample_blurred_screen(uv + ca_offset, actual_blur, blur_mask_val, SCREEN_PIXEL_SIZE);
					vec3 c2 = sample_blurred_screen(uv - ca_offset, actual_blur, blur_mask_val, SCREEN_PIXEL_SIZE);

					if (use_5tap_ca) {
						vec3 c1_half = sample_blurred_screen(uv + ca_offset * 0.5, actual_blur, blur_mask_val, SCREEN_PIXEL_SIZE);
						vec3 c2_half = sample_blurred_screen(uv - ca_offset * 0.5, actual_blur, blur_mask_val, SCREEN_PIXEL_SIZE);
						base_col = ((c1 * ca_color_1) + (c1_half * ca_color_inter_1) + (base_col * ca_color_2) + (c2_half * ca_color_inter_2) + (c2 * ca_color_3)) * v_ca_norm_5tap;
					} else {
						base_col = ((c1 * ca_color_1) + (base_col * ca_color_2) + (c2 * ca_color_3)) * v_ca_norm_3tap;
					}
				}
			}
#endif

			// Decoupled Anamorphic Flare runs once per pixel after CA instead of 3-5x inside CA
			base_col = apply_anamorphic_flare(base_col, uv, actual_blur);

			if (use_gradient_map && grad_before_tonemapping) base_col = apply_gradient_map(base_col, uv, aspect);
			base_col = apply_tonemapping(base_col, uv, aspect);
			if (use_gradient_map && !grad_before_tonemapping) base_col = apply_gradient_map(base_col, uv, aspect);

			vec3 col = clamp(apply_overlays(base_col, uv, SCREEN_PIXEL_SIZE), 0.0, 1.0);
			col = apply_final_diagnostics(col);

			COLOR = vec4(col, 1.0);
#if ENABLE_DEBUG_TOOLS
		}
	}
#endif
}