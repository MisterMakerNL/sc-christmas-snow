// Christmas lights: the ribbon's icons and buttons light up red, green and gold like a string of
// fairy lights, the colours chasing along from left to right. Panels are left as they are.
// Settings: x = chase speed, y = strength.

fn lights_hash(x: u32) -> u32 {
    var h = x * 747796405u + 2891336453u;
    h = ((h >> ((h >> 28u) + 4u)) ^ h) * 277803737u;
    return (h >> 22u) ^ h;
}

fn tint(r: ScRegion) -> vec4<f32> {
    if r.kind == SC_PANEL {
        return vec4<f32>(0.0);
    }
    let speed = max(sc.settings.x, 0.0);
    let strength = clamp(sc.settings.y, 0.0, 1.0);

    // One bulb per 34 points along the window; each step of the chase moves the colours on one.
    let slot = u32(max(floor(r.position.x / 34.0), 0.0)) + u32(max(floor(r.position.y / 60.0), 0.0)) * 7u;
    let tick = u32(floor(sc.time * speed * 2.0));
    let which = (slot + tick) % 3u;
    var colour = vec3<f32>(1.0, 0.02, 0.04);           // red
    if which == 1u { colour = vec3<f32>(0.02, 0.75, 0.12); } // green
    if which == 2u { colour = vec3<f32>(1.0, 0.62, 0.05); }  // gold

    // A gentle glow pulse, and now and then a bulb that flickers like an old string of lights.
    let h = lights_hash(slot * 31u + tick);
    var glow = 0.75 + 0.25 * sin(sc.time * 3.0 + f32(slot));
    if (h & 31u) == 0u {
        glow = 0.25;
    }

    if r.kind == SC_ICON {
        return vec4<f32>(colour, strength * glow * r.enabled);
    }
    return vec4<f32>(colour, 0.22 * strength * glow * r.enabled);
}
