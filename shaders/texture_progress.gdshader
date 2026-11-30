shader_type canvas_item;

// License: CC0
// Author: Ultipuk, https://ultipuk.xyz (Modified for screen-reading, direction, reveal mode, & low-end optimization)

#define USE_TERMINATOR
//#define USE_UV_BASED_TERMINATOR_SIZE

/** Screen texture capturing everything rendered behind this node. */
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

/** 0.0 = underlying textures look normal, 1.0 = full shader color revealed. */
uniform float progress : hint_range(0.0, 1.0) = 0.5;
/** Fill direction in degrees (0 = Right, 90 = Up, 180 = Left, 270 = Down). */
uniform float direction_angle : hint_range(0.0, 360.0, 1.0) = 90.0;

group_uniforms effect_color;
/** Color tint applied to the revealed area (supports alpha blending). */
uniform mediump vec4 tint_color : source_color = vec4(1.0);
/** Make it more gray/grey with lower value (1.0 preserves original saturation). */
uniform mediump float saturation : hint_range(0.0, 4.0) = 0.2;
/** Make it darker with lower value (1.0 preserves original brightness). */
uniform mediump float lightness : hint_range(0.0, 4.0) = 0.4;

#ifdef USE_TERMINATOR
group_uniforms terminator;
/** Terminator color. */
uniform mediump vec4 terminator_color : source_color = vec4(1.0);
	#ifdef USE_UV_BASED_TERMINATOR_SIZE
	/** Terminator size in UV coords. */
	uniform float terminator_size : hint_range(0.0, 1.0) = 0.012;
	#else
	/** Terminator size in screen pixels. */
	uniform float terminator_size_px : hint_range(0.0, 64.0, 1.0) = 4.0;
	#endif
#endif

varying float cutoff;

void vertex() {
	float rad = radians(direction_angle);
	vec2 dir = vec2(cos(rad), -sin(rad));
	float inv_span = 1.0 / (abs(dir.x) + abs(dir.y));

	vec2 fill_axis = dir * inv_span;
	float cutoff_offset = 0.5 - 0.5 * (fill_axis.x + fill_axis.y);

	// Interpolated smoothly across the quad by hardware
	cutoff = dot(UV, fill_axis) + cutoff_offset;
}

void fragment() {
	// Evaluate screen-space derivatives in uniform control flow before any discard
	// to prevent 2x2 pixel quad corruption along transparent sprite edges
	#ifdef USE_TERMINATOR
		#ifndef USE_UV_BASED_TERMINATOR_SIZE
		vec2 cutoff_grad = vec2(dFdx(cutoff), dFdy(cutoff));
		#endif
	#endif

	mediump float mask_alpha = COLOR.a;
	if (mask_alpha <= 0.0001) {
		discard;
	}

	#ifdef USE_TERMINATOR
		#ifdef USE_UV_BASED_TERMINATOR_SIZE
		float half_terminator_size = terminator_size * 0.5;
		#else
		float uv_per_px = length(cutoff_grad);
		float half_terminator_size = (terminator_size_px * 0.5) * uv_per_px;
		#endif

	// Remap sweep slightly past [0, 1] so the terminator cleanly enters at 0.0 and exits at 1.0
	float edge_pad = half_terminator_size + 1e-5;
	float sweep = mix(-edge_pad, 1.0 + edge_pad, progress);
	float effect_end = sweep + half_terminator_size;
	#else
	float sweep = mix(-1e-5, 1.00001, progress);
	float effect_end = sweep;
	#endif

	// Discard untouched unswept pixels before sampling screen_texture or blending
	if (cutoff >= effect_end) {
		discard;
	}

	mediump vec4 color = texture(screen_texture, SCREEN_UV);

	#ifdef USE_TERMINATOR
	bool in_terminator = abs(sweep - cutoff) < half_terminator_size;

	if (in_terminator && terminator_color.a >= 0.999) {
		// Skip luminance and saturation math when fully covered by an opaque terminator
		color.rgb = terminator_color.rgb;
	} else {
		if (cutoff < sweep && tint_color.a > 0.0001) {
			// CRT-style luminance ITU-R BT.601
			mediump float luminance = dot(color.rgb, vec3(0.299, 0.587, 0.114));
			mediump vec3 graded_rgb = mix(vec3(luminance), color.rgb, saturation) * lightness * tint_color.rgb;
			color.rgb = mix(color.rgb, graded_rgb, tint_color.a);
		}
		if (in_terminator) {
			color.rgb = mix(color.rgb, terminator_color.rgb, terminator_color.a);
		}
	}
	#else
	if (tint_color.a > 0.0001) {
		// CRT-style luminance ITU-R BT.601
		mediump float luminance = dot(color.rgb, vec3(0.299, 0.587, 0.114));
		mediump vec3 graded_rgb = mix(vec3(luminance), color.rgb, saturation) * lightness * tint_color.rgb;
		color.rgb = mix(color.rgb, graded_rgb, tint_color.a);
	}
	#endif

	color.a *= mask_alpha;
	COLOR = color;
}