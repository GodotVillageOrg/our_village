shader_type canvas_item;
render_mode unshaded;

group_uniforms Transition;
uniform float elapsed = 0.0;
uniform float mist : hint_range(0.0, 1.0) = 0.0;
uniform float cover : hint_range(0.0, 1.0) = 0.0;
uniform float spread : hint_range(0.0, 1.0) = 0.0; // The room drives dissolve progress.

group_uniforms Cloud_deck;
// Linear RGB data: cloud-top relief, broad weather systems, turbulent eddies.
uniform sampler2D weather_map : repeat_enable, filter_linear;
uniform float cloud_density : hint_range(0.4, 1.8, 0.01) = 1.0;
uniform float cloud_scale : hint_range(0.45, 2.0, 0.01) = 1.0;
uniform float detail_scale : hint_range(0.5, 2.4, 0.01) = 1.0;
uniform float warp_strength : hint_range(0.0, 1.0, 0.01) = 0.47;
uniform float edge_softness : hint_range(0.008, 0.12, 0.001) = 0.040;
uniform float erosion_strength : hint_range(0.0, 1.5, 0.01) = 0.80;
uniform vec2 wind_direction = vec2(0.90, -0.32);
uniform float wind_speed : hint_range(0.0, 0.25, 0.001) = 0.054;

group_uniforms Illumination;
uniform vec4 cloud_tint : source_color = vec4(0.88, 0.89, 0.87, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.23, 0.315, 0.41, 1.0);
uniform vec2 light_direction = vec2(-0.75, -0.66);

vec3 weather(vec2 p) {
	return texture(weather_map, p).rgb;
}

void fragment() {
	vec4 result = vec4(0.0);
	if ((mist > 0.0 || cover > 0.0) && spread < 1.0) {
		float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
		float rows = min(324.0, 1.0 / SCREEN_PIXEL_SIZE.y);
		vec2 grid = max(round(vec2(aspect, 1.0) * rows), vec2(1.0));
		vec2 uv = (floor(UV * grid) + 0.5) / grid;
		vec2 p = (uv - 0.5) * vec2(aspect, 1.0);
		vec2 wind = wind_direction / max(length(wind_direction), 0.001) * wind_speed;
		vec2 sunlight = light_direction / max(length(light_direction), 0.001);
		// Invert part of the controller's cubic ease-out. The middle of the opening
		// has time to erode while the existing thrust still gives it an initial push.
		float dissolve = mix(spread, 1.0 - pow(1.0 - spread, 0.333333), 0.57);
		vec2 regional_uv = p * 0.27 - wind * elapsed * 0.09 + vec2(0.31, 0.73);
		vec3 region = weather(regional_uv);
		float crossing = p.y + 0.24 * p.x + (region.g - 0.5) * 0.22;
		float shear = smoothstep(-0.26, 0.24, crossing) * 2.0 - 1.0;
		vec2 retreat = vec2(0.13 * shear + (region.g - 0.5) * 0.16, 0.17 * shear);
		vec2 drifted = p - wind * elapsed - retreat * dissolve;
		vec2 q = drifted * (0.50 * cloud_scale) + vec2(0.637, 0.351);
		vec2 warp = vec2(region.g, weather(regional_uv + vec2(0.37, 0.22)).g) - 0.5;
		q += warp * (0.092 * warp_strength);
		vec3 top = weather(q);
		vec3 detail = weather(q * (1.53 * detail_scale) - wind * elapsed * 0.13 + vec2(0.17, 0.62));
		float height = top.r;
		float thickness = clamp(0.54 * height + 0.32 * region.g + 0.14 * top.b
				+ (cloud_density - 1.0) * 0.32, 0.0, 1.0);

		// A high-left sun illuminates the slope of a shared continuous cloud top.
		// The longer look towards the sun gives thick banks a soft lee-side shadow.
		float near_top = weather(q + sunlight * 0.0045).r;
		float far_top = weather(q + sunlight * 0.024).r;
		float local_light = clamp((height - near_top) * 1.72, -0.38, 0.32);
		float cast_shadow = max(0.0, far_top - height - 0.055);
		float lit_top = 0.41 + 0.48 * thickness + local_light
				+ (height - far_top) * 0.24 - cast_shadow * 0.30 + (detail.b - 0.5) * 0.047;
		float shoulder = lit_top - 0.58;
		lit_top = 0.58 + shoulder / (1.0 + 0.58 * abs(shoulder));
		// Where the upper deck thins, the slower, blue-grey strata become visible.
		float moisture = 0.42 * region.g + 0.26 * top.g + 0.32 * height;
		float top_weight = smoothstep(0.10, 0.63, moisture);
		float tone = mix(0.30 + 0.37 * region.r, lit_top, top_weight);
		vec3 cloud = mix(shadow_color.rgb, cloud_tint.rgb, tone);

		// Incoming masses approach from staggered sides, with thin moving haze ahead.
		vec2 frame = uv * 2.0 - 1.0;
		float diagonal = frame.y + 0.22 * frame.x + (region.g - 0.5) * 0.43;
		float border = 0.92 - min(0.94, 0.46 * abs(frame.x - 0.13 * frame.y) + 0.66 * abs(diagonal));
		float roughness = (detail.b - 0.5) * 0.093 * erosion_strength;
		float entry = cover * 1.27 - 0.16 - border + (region.g - 0.5) * 0.39
				+ (height - 0.5) * 0.31 + roughness + (cloud_density - 1.0) * 0.11;
		float thick_in = smoothstep(-edge_softness, edge_softness * 1.5, entry) * smoothstep(0.0, 0.12, cover);
		float veil_in = mist * smoothstep(-0.34, 0.06, entry + mist * 0.17)
				* (0.10 + 0.27 * thickness) + mist * smoothstep(0.40, 0.89, detail.g) * 0.11;
		float occlusion = mix(1.0 - (1.0 - thick_in) * (1.0 - veil_in), 1.0, smoothstep(0.78, 1.0, cover));

		if (spread > 0.0) {
			// An independent Cartesian weather field gives each part of the deck its
			// own clearing time. Thin channels connect before the denser islands lift.
			// There is no polar coordinate or radial texture in the break-up.
			vec3 gap = weather(p * 0.42 + vec2(0.31, 0.58) - wind * elapsed * 0.05);
			float channel = frame.y + 0.34 * frame.x + (gap.g - 0.5) * 0.58 + 0.14 * sin(3.7 * frame.x);
			float travel = 0.47 * abs(channel) + 0.36 * abs(frame.x + 0.14 * frame.y);
			float pockets = (gap.g - 0.5) * 0.27 + (gap.b - 0.5) * 0.15;
			float breaks = (height - 0.5) * 0.23 + roughness + (thickness - 0.5) * 0.14;
			float arrival = 0.035 + travel + pockets + breaks;
			float threshold = mix(-0.25, 1.28, dissolve);
			float rim = arrival - threshold;
			float upper = smoothstep(-edge_softness, edge_softness, rim);
			float lower = smoothstep(-edge_softness * 2.7, edge_softness,
					rim + 0.033 + (detail.r - 0.5) * 0.097 * erosion_strength);
			float skirt = (1.0 - upper) * lower * 0.48;
			cloud = mix(cloud, mix(shadow_color.rgb, cloud_tint.rgb, 0.30), skirt);
			float remaining = upper + skirt;
			occlusion *= mix(1.0, remaining, smoothstep(0.0, 0.07, spread)) * (1.0 - smoothstep(0.92, 1.0, dissolve));
		}
		result = vec4(cloud, occlusion);
	}
	COLOR = result;
}
