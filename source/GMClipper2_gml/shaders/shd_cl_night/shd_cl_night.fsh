// Meteor night: the sky, and the ground with its layers, its grass and the light of the meteors
precision highp float;
varying vec2 v_uv;
varying vec4 v_color;
uniform sampler2D u_soft; // the ground, blurred: how deep inside it a place is
uniform sampler2D u_heat;
uniform float u_time;
uniform vec4 u_lights[8]; // x, y, height above the picture, strength
float dice(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float soft(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y); }
float cloud(vec2 p) { return soft(p) * 0.52 + soft(p * 2.03 + 7.1) * 0.27 + soft(p * 4.1 + 3.3) * 0.14 + soft(p * 8.3) * 0.07; }
float hills(float x, float a, float b) { return a * (soft(vec2(x * b, a)) + 0.5 * soft(vec2(x * b * 2.3, a + 9.0)) + 0.25 * soft(vec2(x * b * 5.1, a + 4.0))); }
void main()
{
    vec2 p = v_uv * vec2(1280.0, 720.0);
    float solid = texture2D(gm_BaseTexture, v_uv).r;
    // the sky, the moon and three rows of mountains
    vec3 sky = mix(vec3(0.012, 0.020, 0.075), vec3(0.20, 0.11, 0.24), pow(clamp(p.y / 520.0, 0.0, 1.0), 1.7));
    sky += vec3(0.55, 0.25, 0.14) * 0.42 * pow(clamp((p.y - 170.0) / 330.0, 0.0, 1.0), 3.0);
    vec2 s = floor(p / 2.6);
    float star = dice(s);
    sky += vec3(0.8, 0.9, 1.0) * step(0.9972, star) * (0.35 + 0.65 * fract(star * 7919.0)) * (0.7 + 0.3 * sin(u_time * 3.0 + star * 900.0)) * clamp(1.0 - p.y / 400.0, 0.0, 1.0);
    sky += vec3(0.16, 0.13, 0.30) * smoothstep(0.45, 0.85, cloud(p * 0.006 + vec2(u_time * 0.010, 0.0))) * 0.55;
    float m = length(p - vec2(1040.0, 128.0));
    vec3 moon = vec3(0.80, 0.74, 0.64) * (0.45 + 0.75 * cloud(p * 0.045 + 5.0));
    sky = mix(sky + vec3(0.45, 0.42, 0.55) * exp(-m * 0.011) * 0.55, moon, smoothstep(46.0, 44.5, m));
    float edge = 420.0 - hills(p.x, 120.0, 0.006);
    sky = mix(sky, vec3(0.135, 0.085, 0.195) + 0.05 * (p.y - edge) / 200.0, smoothstep(0.0, 1.5, p.y - edge));
    edge = 480.0 - hills(p.x + 700.0, 110.0, 0.009);
    sky = mix(sky, vec3(0.080, 0.055, 0.135) + 0.05 * (p.y - edge) / 200.0, smoothstep(0.0, 1.5, p.y - edge));
    // the ground
    vec2 e = vec2(4.0 / 1280.0, 4.0 / 720.0);
    float deep = texture2D(u_soft, v_uv).r, heat = texture2D(u_heat, v_uv).r;
    vec2 slope = vec2(texture2D(u_soft, v_uv + vec2(e.x, 0.0)).r - texture2D(u_soft, v_uv - vec2(e.x, 0.0)).r, texture2D(u_soft, v_uv + vec2(0.0, e.y)).r - texture2D(u_soft, v_uv - vec2(0.0, e.y)).r);
    float grain = cloud(p * 0.11), inner = smoothstep(0.42, 1.0, deep);
    vec2 bump = vec2(cloud(p * 0.09 + vec2(0.5, 0.0)) - cloud(p * 0.09 - vec2(0.5, 0.0)), cloud(p * 0.09 + vec2(0.0, 0.5)) - cloud(p * 0.09 - vec2(0.0, 0.5)));
    vec3 n = normalize(vec3(-slope * 5.0 - bump * 1.3, 0.55));
    float layer = p.y + 34.0 * (cloud(vec2(p.x * 0.006, p.y * 0.002)) - 0.5) * 2.0;
    vec3 earth = mix(vec3(0.30, 0.16, 0.09), vec3(0.50, 0.31, 0.16), step(0.5, fract(layer / 46.0)));
    earth = mix(earth, vec3(0.25, 0.23, 0.27), smoothstep(505.0, 520.0, layer));
    earth = mix(earth, vec3(0.16, 0.15, 0.21), smoothstep(610.0, 625.0, layer));
    earth *= 0.65 + 0.7 * grain;
    float pebble = smoothstep(0.70, 0.76, soft(p * 0.16 + 31.0));
    earth = mix(earth, earth * 1.7 + 0.03, pebble * 0.6);
    float top = smoothstep(0.25, 0.75, -n.y) * smoothstep(0.97, 0.80, deep + 0.16 * (soft(vec2(p.x * 0.55, 1.0)) - 0.5)) * smoothstep(0.22, 0.05, heat);
    earth = mix(earth, mix(vec3(0.12, 0.36, 0.14), vec3(0.34, 0.58, 0.18), soft(p * 0.35)), top);
    vec3 light = vec3(0.15, 0.15, 0.24) + vec3(0.50, 0.55, 0.85) * max(dot(n, normalize(vec3(0.45, -0.75, 0.45))), 0.0) * (1.0 - inner * 0.75) * 0.75;
    vec3 glow = vec3(0.0);
    for (int i = 0; i < 8; i++)
    {
        vec3 to = vec3(u_lights[i].xy - p, u_lights[i].z);
        float d = length(to);
        float fall = u_lights[i].w / (1.0 + d * d * 0.00016);
        light += vec3(1.0, 0.48, 0.18) * fall * 2.6 * max(dot(n, to / d), 0.0) * (1.0 - inner * 0.6);
        glow += vec3(1.0, 0.42, 0.16) * fall;
    }
    vec3 c = earth * light * (1.5 - 0.65 * inner);
    // crystals in the deep
    vec2 cell = floor(p / 74.0), at = (fract(p / 74.0) - 0.5) * 74.0;
    float luck = dice(cell + 3.0);
    vec2 from = at - (vec2(dice(cell + 11.0), dice(cell + 17.0)) - 0.5) * 40.0;
    float tall = 0.6 + 0.8 * dice(cell + 23.0), lean = (dice(cell + 29.0) - 0.5) * 1.2;
    vec2 q = vec2(from.x + from.y * lean, from.y);
    float gem = step(0.60, luck) * smoothstep(0.90, 1.0, deep) * step(430.0, p.y);
    float body = smoothstep(1.0, 0.86, abs(q.x) / 5.5 + abs(q.y) / (13.0 * tall));
    float second = smoothstep(1.0, 0.86, abs(q.x - 7.0 - q.y * 0.5) / 3.5 + abs(q.y - 4.0) / 8.0);
    vec3 tint = luck > 0.86 ? vec3(1.0, 0.32, 0.75) : (luck > 0.73 ? vec3(0.25, 0.95, 0.85) : vec3(0.45, 0.50, 1.0));
    float shine = 0.75 + 0.25 * sin(u_time * 1.7 + luck * 90.0);
    c += tint * gem * (exp(-length(from) * 0.075) * 0.16 * shine);
    c = mix(c, tint * (q.x > 0.0 ? 0.42 : 0.80) * shine, gem * max(body, second * 0.9));
    float ember = heat * smoothstep(0.98, 0.45, deep) * (0.55 + 0.75 * grain);
    c += vec3(1.9, 0.52, 0.09) * ember * ember * 1.5 + vec3(0.7, 0.5, 0.2) * smoothstep(0.75, 1.0, ember);
    sky += glow * 0.055;
    c = mix(sky, c, solid);
    c = c / (1.0 + c * 0.25) * 1.18;
    c *= 1.0 - 0.25 * pow(length(v_uv - 0.5) * 1.35, 3.0);
    gl_FragColor = vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 1.9)), 1.0);
}
