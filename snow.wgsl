// Snowfall: five layers of flakes (small and slow far away, big, soft and fast up close) that
// sway as they fall and drift with the wind, twinkling stars behind them, and a sparkling snow
// drift along the bottom of the view. Stateless: everything comes from hashes and sc.time.
// Settings: x = speed, y = snow amount, z = wind, w = snow drift height.

const LAYERS: u32 = 5u;
const TAU: f32 = 6.2831853;

fn snow_hash(x: u32) -> u32 {
    var h = x * 747796405u + 2891336453u;
    h = ((h >> ((h >> 28u) + 4u)) ^ h) * 277803737u;
    return (h >> 22u) ^ h;
}

fn snow_mix(a: u32, b: u32) -> u32 {
    return snow_hash(a ^ (b * 2654435761u + 0x9e3779b9u));
}

fn snow_unit(h: u32) -> f32 {
    return f32(h & 0xffffffu) / 16777216.0;
}

fn snow_cell_id(id: vec2<f32>, salt: u32) -> u32 {
    return snow_mix(snow_mix(bitcast<u32>(i32(id.x)), bitcast<u32>(i32(id.y))), salt);
}

// Coverage 0..1 of the flakes of one layer at point p (in points). depth: 0 far, 1 near.
fn snow_layer(p: vec2<f32>, layer: u32, depth: f32, t: f32, amount: f32, wind: f32) -> f32 {
    let cell = mix(26.0, 96.0, depth);
    let fall = mix(16.0, 75.0, depth);
    let drift_x = wind * mix(10.0, 45.0, depth);
    let q = p - vec2<f32>(drift_x * t, fall * t);
    let id = floor(q / cell);
    let local = q - id * cell;

    let h = snow_cell_id(id, layer * 7919u + 13u);
    if snow_unit(h) > amount {
        return 0.0;
    }
    let h2 = snow_mix(h, 2u);
    let h3 = snow_mix(h, 3u);
    let h4 = snow_mix(h, 4u);

    // Where in its cell the flake sits, swaying from side to side as it falls.
    var centre = cell * (vec2<f32>(0.2) + 0.6 * vec2<f32>(snow_unit(h2), snow_unit(h3)));
    let sway_rate = mix(0.5, 1.4, snow_unit(h4));
    centre.x += sin(t * sway_rate + snow_unit(h4) * TAU) * cell * 0.15;

    let radius = mix(0.9, 4.2, depth) * mix(0.6, 1.25, snow_unit(h3 ^ h2));
    let soft = mix(0.5, 2.2, depth * depth);
    let v = local - centre;
    let d = length(v);

    // Near flakes get six soft arms that slowly turn: a hint of a real snowflake.
    let angle = atan2(v.y, v.x) + t * (snow_unit(h2) - 0.5);
    let arms = mix(1.0, 0.72 + 0.4 * abs(cos(3.0 * angle)), smoothstep(0.55, 1.0, depth));
    let r = radius * arms;
    let body = 1.0 - smoothstep(r - soft * 0.5, r + soft, d);
    return body * mix(0.5, 0.95, depth);
}

fn background(px: ScPixel) -> vec4<f32> {
    let speed = max(sc.settings.x, 0.0);
    let amount = clamp(sc.settings.y, 0.0, 1.0);
    let wind = sc.settings.z;
    let drift = max(sc.settings.w, 0.0);

    let p = px.position / max(sc.scale, 0.01);
    let view = sc.size / max(sc.scale, 0.01);
    let t = sc.time * speed;

    // Snow is white on a dark view and a soft blue-grey on a light one, so it always shows.
    let flake_col = mix(vec3<f32>(0.32, 0.42, 0.62), vec3<f32>(1.0, 1.0, 1.0), sc.dark);

    // Premultiplied colour and alpha, built back to front.
    var col = vec3<f32>(0.0);
    var a = 0.0;

    // Stars in the upper part of a dark sky, each twinkling at its own pace.
    let star_cell = 30.0;
    let sid = floor(p / star_cell);
    let sh = snow_cell_id(sid, 977u);
    if sc.dark > 0.5 && snow_unit(sh) < 0.22 {
        let sh2 = snow_mix(sh, 1u);
        let star_pos = star_cell * (vec2<f32>(0.15) + 0.7 * vec2<f32>(snow_unit(sh2), snow_unit(snow_mix(sh, 3u))));
        let sd = length(p - sid * star_cell - star_pos);
        let twinkle = 0.45 + 0.55 * sin(sc.time * mix(0.8, 2.6, snow_unit(sh2)) + snow_unit(sh) * 40.0);
        let height = 1.0 - smoothstep(0.25, 0.75, p.y / max(view.y, 1.0));
        let star = (1.0 - smoothstep(0.3, 1.3, sd)) * twinkle * height * 0.9;
        let warm = mix(vec3<f32>(1.0, 0.85, 0.45), vec3<f32>(0.9, 0.95, 1.0), snow_unit(sh2));
        col = warm * star;
        a = star;
    }

    // Flakes, far layer first.
    for (var i = 0u; i < LAYERS; i++) {
        let depth = f32(i) / f32(LAYERS - 1u);
        let f = clamp(snow_layer(p, i, depth, t, amount, wind), 0.0, 1.0);
        col = flake_col * f + col * (1.0 - f);
        a = f + a * (1.0 - f);
    }

    // A wavy snow drift along the bottom, brighter on top, with glints that sparkle.
    if drift > 0.0 {
        let x = p.x;
        let h = drift * (30.0 + 11.0 * sin(x * 0.011 + 1.3) + 6.0 * sin(x * 0.029 + 0.4)
            + 3.0 * sin(x * 0.071 + 2.0));
        let up = view.y - p.y;
        let cover = 1.0 - smoothstep(h - 1.2, h + 1.2, up);
        if cover > 0.0 {
            let depth_in = clamp(up / max(h, 1.0), 0.0, 1.0);
            let shade = mix(vec3<f32>(0.55, 0.66, 0.88), vec3<f32>(1.0, 1.0, 1.0), pow(depth_in, 0.6));
            let lit = mix(shade * vec3<f32>(0.75, 0.8, 0.95), shade, sc.dark);

            let gid = floor(p / 5.0);
            let gh = snow_cell_id(gid, 4243u);
            var glint = 0.0;
            if snow_unit(gh) < 0.08 {
                let pulse = sin(sc.time * mix(1.5, 4.0, snow_unit(snow_mix(gh, 1u))) + snow_unit(gh) * 90.0);
                glint = smoothstep(0.6, 1.0, pulse);
            }
            let gold = vec3<f32>(1.0, 0.8, 0.3);
            let ground = mix(lit, mix(vec3<f32>(1.0), gold, snow_unit(gh) * 10.0), glint);
            col = ground * cover + col * (1.0 - cover);
            a = cover + a * (1.0 - cover);
        }
    }

    return vec4<f32>(col / max(a, 0.0001), clamp(a, 0.0, 1.0));
}
