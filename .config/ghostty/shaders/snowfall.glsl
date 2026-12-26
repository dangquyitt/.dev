const float TAU = 6.2831853;
const int LAYERS = 6;
const int CRYSTAL_FROM_LAYER = 3;
const float FALL_SPEED = 0.012;
const float SNOW_OPACITY = 0.32;
const float FOCUS_FADE_SECONDS = 1.5;
const float SCENE_VARIETY_SECONDS = 600.0;
const vec3 SNOW_COLOR = vec3(0.85, 0.90, 1.0);

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float segment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

float crystal(vec2 p, float radius, float blur) {
    p /= radius;
    float sector = TAU / 6.0;
    float angle = atan(p.y, p.x);
    angle = abs(mod(angle + sector * 0.5, sector) - sector * 0.5);
    p = length(p) * vec2(cos(angle), sin(angle));

    vec2 branch = vec2(0.5, 0.8660254);
    float d = segment(p, vec2(0.0), vec2(1.0, 0.0));
    d = min(d, segment(p, vec2(0.40, 0.0), vec2(0.40, 0.0) + branch * 0.26));
    d = min(d, segment(p, vec2(0.68, 0.0), vec2(0.68, 0.0) + branch * 0.20));

    float edge = blur / radius;
    return 1.0 - smoothstep(0.035, 0.035 + edge, d);
}

float snowLayer(vec2 uv, int index, float pixel, float time) {
    float depth = float(index) / float(LAYERS - 1);
    float cells = mix(16.0, 4.5, depth);
    float seed = float(index) * 17.0;

    vec2 p = uv * cells;
    p.x += seed + sin(time * 0.12 + seed) * 0.4;
    float column = floor(p.x);
    float speed = FALL_SPEED * mix(0.45, 1.3, depth) * mix(0.8, 1.2, hash(vec2(column, seed)));
    p.y -= time * speed * cells;
    p.y += hash(vec2(column, seed + 5.0)) * 10.0;

    vec2 cell = vec2(column, floor(p.y));
    float random = hash(cell + seed);
    if (random > 0.3) {
        return 0.0;
    }

    float phase = hash(cell + seed + 7.0) * TAU;
    vec2 drift = vec2(0.16 * sin(time * 0.45 + phase), 0.09 * sin(time * 0.7 + phase * 2.0));
    vec2 center = vec2(0.5, mix(0.40, 0.60, hash(cell + seed + 3.0))) + drift;
    vec2 local = fract(p) - center;
    float blur = 2.0 * pixel * cells;
    float brightness = mix(0.45, 1.0, depth);

    if (index < CRYSTAL_FROM_LAYER) {
        float radius = mix(0.04, 0.08, hash(cell + seed + 11.0));
        return brightness * (1.0 - smoothstep(radius * 0.3, radius + blur, length(local)));
    }

    float radius = mix(0.10, 0.17, hash(cell + seed + 11.0));
    if (length(local) > radius * 1.1 + blur) {
        return 0.0;
    }

    float spin = time * mix(-0.25, 0.25, hash(cell + seed + 13.0)) + phase;
    local = mat2(cos(spin), -sin(spin), sin(spin), cos(spin)) * local;
    return brightness * crystal(local, radius, blur);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 terminal = texture(iChannel0, fragCoord / iResolution.xy);
    fragColor = terminal;

    float luminance = dot(terminal.rgb, vec3(0.2126, 0.7152, 0.0722));
    float behindText = 1.0 - smoothstep(0.18, 0.36, luminance);
    float focusedSeconds = iTime - iTimeFocus;
    float focusFade = iFocus > 0 ? smoothstep(0.0, FOCUS_FADE_SECONDS, focusedSeconds) : 0.0;
    float opacity = SNOW_OPACITY * behindText * focusFade;
    if (opacity <= 0.0) {
        return;
    }

    vec2 uv = fragCoord / iResolution.y;
    float pixel = 1.0 / iResolution.y;
    float time = focusedSeconds + mod(iTimeFocus, SCENE_VARIETY_SECONDS);
    float snow = 0.0;
    for (int i = 0; i < LAYERS; i++) {
        snow = max(snow, snowLayer(uv, i, pixel, time));
    }
    fragColor.rgb = mix(terminal.rgb, SNOW_COLOR, snow * opacity);
}
