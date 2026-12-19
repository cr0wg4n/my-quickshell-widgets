#version 440
// Flat wireframe globe (orthographic) from world.png (see tools/make-globe.py for its channels).
// After editing, run tools/make-globe.py (no arguments) to rebuild globe.frag.qsb.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float spin;     // longitude facing the viewer, radians
    float tilt;     // latitude facing the viewer, radians
    float pixel;    // one pixel, in globe radii
    float pulse;    // ring growth, 0..1
    float hasPin;   // 1 when the location is known
    vec2 pin;       // longitude, latitude of the location, radians
    vec2 country;   // ISO letters, A=1..Z=26; 0 = none
    vec4 ocean;
    vec4 line;      // outlines and grid
    vec4 highlight;
};
layout(binding = 1) uniform sampler2D map;

const float PI = 3.14159265;

// Point on the sphere under screen position p, with x/z relative to the facing longitude.
vec3 surface(vec2 p) {
    float z = sqrt(max(0.0, 1.0 - dot(p, p)));
    return vec3(p.x, z * sin(tilt) + p.y * cos(tilt), z * cos(tilt) - p.y * sin(tilt));
}

// 1 on a line about one pixel wide, where d is the distance to it and w the size of a pixel.
float stroke(float d, float w) { return 1.0 - smoothstep(0.4 * w, 1.2 * w, d); }

// Distance from a to the nearest multiple of b.
float toMultiple(float a, float b) { return abs(a - b * floor(a / b + 0.5)); }

void main() {
    vec2 p = vec2(qt_TexCoord0.x * 2.0 - 1.0, 1.0 - qt_TexCoord0.y * 2.0);
    float r = length(p);

    // 3x3 samples: their average smooths the fill, and differing countries mean an outline.
    vec3 texels[9];
    float isLand = 0.0, isCountry = 0.0, outline = 0.0;
    for (int i = 0; i < 9; i++) {
        vec3 s = surface(p + vec2(mod(float(i), 3.0) - 1.0, floor(float(i) / 3.0) - 1.0) * pixel * 0.6);
        float lon = spin + atan(s.x, s.z);
        vec2 uv = vec2(fract(lon / (2.0 * PI) + 0.5), 0.5 - asin(clamp(s.y, -1.0, 1.0)) / PI);
        texels[i] = textureLod(map, uv, 0.0).rgb;
        vec2 miss = abs(texels[i].gb * 255.0 / 9.0 - country);
        isLand += step(0.2, texels[i].r) / 9.0;
        isCountry += (country.x > 0.0 && max(miss.x, miss.y) < 0.5) ? 1.0 / 9.0 : 0.0;
    }
    for (int i = 0; i < 9; i++)
        outline += any(greaterThan(abs(texels[i].gb - texels[4].gb), vec2(0.01))) ? 1.0 / 4.0 : 0.0;
    outline = min(outline, 1.0);

    // Grid every 15 degrees. The second atan has its jump elsewhere, so min() hides the seam.
    vec3 s = surface(p);
    float lat = asin(clamp(s.y, -1.0, 1.0));
    float lon = spin + atan(s.x, s.z);
    float latPixel = fwidth(lat);
    float lonPixel = min(fwidth(lon), fwidth(atan(-s.x, -s.z)));
    float step15 = PI / 12.0;
    float nearPole = step(5.1 * step15, abs(lat)); // meridians stop where they would crowd
    float grid = max(stroke(toMultiple(lat, step15), latPixel),
                     stroke(toMultiple(lon, step15), lonPixel) * (1.0 - nearPole));

    // Parallel and meridian of the location; the parallel shows even when the country is behind.
    float cross = hasPin * max(stroke(abs(lat - pin.y), latPixel),
                               stroke(toMultiple(lon - pin.x, 2.0 * PI), lonPixel) * (1.0 - nearPole));

    vec3 color = mix(ocean.rgb, line.rgb, grid * 0.22);
    color = mix(color, line.rgb, isLand * 0.16);
    color = mix(color, line.rgb, outline * 0.8);
    color = mix(color, highlight.rgb, cross * 0.55);
    color = mix(color, highlight.rgb, isCountry * 0.9);

    // Pulsing ring around the location. On the far side the distance is large, so it hides itself.
    float lonToPin = pin.x - spin;
    vec3 pinPoint = vec3(cos(pin.y) * sin(lonToPin), sin(pin.y), cos(pin.y) * cos(lonToPin));
    float d = distance(s, pinPoint);
    color = mix(color, highlight.rgb, hasPin * stroke(abs(d - 0.05 - 0.17 * pulse), pixel) * (1.0 - pulse));
    color = mix(color, ocean.rgb, hasPin * (1.0 - smoothstep(0.03, 0.03 + pixel, d)));

    color = mix(color, line.rgb, stroke(1.0 - pixel - r, pixel) * 0.8); // rim
    float alpha = (1.0 - smoothstep(1.0 - pixel, 1.0, r)) * qt_Opacity;
    fragColor = vec4(color * alpha, alpha);
}
