// A white model's look, as an architect's plaster model or clay render, after DepthEdges and
// Normal: every
// color turned to its value and the values pressed into a narrow range of whites (an accent's hue
// kept, if asked; the darkest left black, a section's poché), so the light and the shapes alone
// tell the surfaces apart (or, matte, the values a studio's lights' on the surfaces alone, a clay
// render's: the scene's textures gone); darker where surfaces meet, an ambient obscurance from the
// depth; the creases lit and shaded, a fine outline along the jumps; the sky, if asked, a pale gradient.
// its samplers read in high precision, whatever comes before (a phone's GPU's default is low)
precision highp sampler2D;
uniform sampler2D colorTexture;
// how much brighter a convex edge gets, how much darker a concave one
uniform float light;
uniform float shade;
// the edges' bevel, in meters, a pixel at the least; how much of the ink the outline takes, 0 for none
uniform float bevel;
uniform float outline;
uniform vec3 ink;
// the colors' saturation, 0 for white, and a factor each of red, green and blue: the plaster's tint
uniform float saturation;
uniform vec3 warm;
// the darkest and the lightest values, the scene's black and white; the value under which a color
// keeps it, 0 for none
uniform vec2 values;
uniform float poche;
// how much of a color's value is the studio's lights' on its surface rather than its own, from 0 to 1
uniform float matte;
// how much darker a corner gets, and how wide its shadow is, in meters
uniform float occlusion;
uniform float radius;
// the sky's gradient, from the top of the screen to its bottom; w 0 to keep the sky
uniform vec4 skyTop;
uniform vec4 skyBottom;
in vec2 v_textureCoordinates;

// the darkest colors' values, under the poché's, kept as they are rather than pressed into the
// whites, fading into them over these shares of it: an architect's poché, solid black, or a text's
const vec2 POCHE = vec2(0.6, 1.4);
// the studio's lights, those of Blender's solid viewport (Cesium has none): each its direction in
// eye coordinates, turning with the view, and its strength, then how far each wraps around the
// surface; the key from above the viewer's left shoulder, a fill from below right, a top, a back;
// the clay they light, Blender's 0.8 less its highlights' share
const vec4 LIGHTS[4] = vec4[4](vec4(-0.4082, 0.3469, 0.8444, 0.53), vec4(0.6245, -0.5621, -0.5423, 0.08),
  vec4(0.5217, 0.8261, 0.213, 0.04), vec4(-0.3525, 0.1709, -0.9201, 0.03));
const float WRAPS[4] = float[4](0.0, 0.2, 0.48, 0.53);
const float CLAY = 0.76;
// the occlusion: its widest, in pixels; its samples, on a spiral turned by the golden angle, the
// spiral itself turned from pixel to pixel; how steeply above the surface a sample rises to count
// (the normal from the depth is not exact), and how far from the pixel, in meters, a pixel and a
// half at the least (the depth's own steps on a flat wall not counted); how many pixels wide the
// disc is to show, fading in (zoomed out, its samples fall within the depth's noise)
const float RING = 48.0;
const int SAMPLES = 12;
const float GOLDEN = 2.39996;
const float BIAS = 0.15;
const float NEAREST = 0.05;
const vec2 SHOWN = vec2(3.0, 8.0);

// the clay's value under the studio's lights on a surface of normal n, as Blender's solid viewport
// (workbench_get_world_lighting, its highlights left out): the lights summed in linear values,
// each wrapped, then encoded for the screen; about 0.63 facing the viewer, 0.2 turned down
float studioAt(vec3 n) {
  float sum = 0.0;
  for (int i = 0; i < 4; i++) {
    float w = 1.0 + WRAPS[i];
    sum += LIGHTS[i].w * clamp((dot(n, LIGHTS[i].xyz) + WRAPS[i]) / (w * w), 0.0, 1.0);
  }
  return czm_linearToSrgb(vec3(CLAY * sum)).r;
}

// how much the surfaces around uv close in over it, from 0 to 1, as the Alchemy ambient obscurance
// (McGuire et al. 2011): the share of the samples around it, in a disc of the radius, that rise
// above its surface (its normal from the depth's slopes), each the more as it rises steeper, none
// farther than the radius; a corner's foot about a half, a flat floor none. p its eye coordinates, n
// their slopes' normal
float occludedAt(vec2 uv, vec3 p, vec3 n, float pixel) {
  float reach = min(radius, RING * pixel);
  float shown = smoothstep(SHOWN.x, SHOWN.y, reach / pixel);
  if (shown == 0.0) {
    return 0.0;
  }
  // turned toward the eye
  vec3 eye = czm_orthographicIn3D == 1.0 ? vec3(0.0, 0.0, 1.0) : normalize(-p);
  n = dot(n, eye) < 0.0 ? -n : n;
  float nearest = max(NEAREST, 1.5 * pixel);
  float spin = 6.2832 * fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
  float sum = 0.0;
  for (int i = 0; i < SAMPLES; i++) {
    float a = float(i) * GOLDEN + spin;
    vec2 o = vec2(cos(a), sin(a)) * (float(i) + 0.5) / float(SAMPLES) * reach / pixel / czm_viewport.zw;
    vec4 q = eyeAt(depthTexture, uv + o);
    vec3 v = q.xyz - p;
    float d = length(v);
    if (q.w > 0.0 && d > nearest) {
      sum += max(0.0, dot(v / d, n) - BIAS) * (1.0 - smoothstep(0.5 * reach, reach, d));
    }
  }
  return shown * sum / float(SAMPLES);
}

void main() {
  vec2 uv = v_textureCoordinates;
  // the surface's normal from the depth's slopes, read before any pixel returns, in step with its
  // neighbors
  vec3 p = eyeAt(depthTexture, uv).xyz;
  vec3 normal = normalize(cross(dFdx(p), dFdy(p)));
  vec4 sceneColor = texture(colorTexture, uv);
  float c = depthAt(uv);
  if (c == SKY) {
    out_FragColor = skyTop.w > 0.0 ? vec4(skyAt(uv, skyTop, skyBottom), 1.0) : sceneColor;
    return;
  }
  float pixel = pixelAt(c);
  // the color's value pressed between the darkest and the lightest, but the darkest's; its hue as
  // saturated as asked, scaled down rather than clipped where a channel would pass 1
  float value = czm_luminance(sceneColor.rgb);
  float kept = poche > 0.0 ? 1.0 - smoothstep(POCHE.x * poche, POCHE.y * poche, value) : 0.0;
  // matte, the value the studio's lights give the surface (its normal across the nearer of its
  // neighbors each way: dFdx and dFdy, shared by a block of four pixels, would speckle the
  // silhouettes), whatever its color's own, the poché's too
  float lit = matte > 0.0 ? mix(value, studioAt(normalAt(depthTexture, uv, p, 1.0)), matte) : value;
  kept *= 1.0 - matte;
  float pressed = mix(mix(values.x, values.y, lit), value, kept);
  // a black has no hue: it takes the value alone
  vec3 hue = value > 1e-4 ? sceneColor.rgb * pressed / value : vec3(pressed);
  vec3 color = mix(vec3(pressed), hue / max(1.0, max(hue.r, max(hue.g, hue.b))), saturation);
  float steps = clamp(bevel / pixel, 1.0, BEVEL);
  if (light != 0.0 || shade != 0.0) {
    float crease = creaseOf(neighborsAt(uv, c, steps), c, steps * pixel, pixel);
    color *= 1.0 + (crease > 0.0 ? light : shade) * crease;
  }
  if (occlusion > 0.0) {
    color *= 1.0 - occlusion * occludedAt(uv, p, normal, pixel);
  }
  color *= warm;
  if (outline > 0.0) {
    color = mix(color, ink, clamp(outline * outlineAt(uv, c, pixel), 0.0, 1.0));
  }
  out_FragColor = vec4(clamp(color, 0.0, 1.0), sceneColor.a);
}
