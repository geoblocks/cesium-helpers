// A toy's look, as an isometric game's, after DepthEdges: the edges lit where the surface bends
// outward and shaded where it bends inward, rounded as molded plastic close up; an outline along
// the jumps, on their near side, a mix toward an ink (black: a darker shade of the color); the
// colors a little richer and warmer; the sky, if asked, a soft gradient.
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
// the colors' saturation, and a factor each of red, green and blue
uniform float saturation;
uniform vec3 warm;
// the sky's gradient, from the top of the screen to its bottom; w 0 to keep the sky
uniform vec4 skyTop;
uniform vec4 skyBottom;
in vec2 v_textureCoordinates;

void main() {
  vec2 uv = v_textureCoordinates;
  vec4 sceneColor = texture(colorTexture, uv);
  float c = depthAt(uv);
  if (c == SKY) {
    out_FragColor = skyTop.w > 0.0 ? vec4(skyAt(uv, skyTop, skyBottom), 1.0) : sceneColor;
    return;
  }
  float pixel = pixelAt(c);
  // the neighbors a bevel's width away: the bend measured over it, strongest on the edge and fading
  // to nothing a bevel off, a rounded edge's highlight
  float steps = clamp(bevel / pixel, 1.0, BEVEL);
  vec3 color = sceneColor.rgb;
  // the creases' neighbours read only when they light or shade: a scene drawing its own edges asks for neither
  if (light != 0.0 || shade != 0.0) {
    float crease = creaseOf(neighborsAt(uv, c, steps), c, steps * pixel, pixel);
    color *= 1.0 + (crease > 0.0 ? light : shade) * crease;
  }
  color = czm_saturation(color, saturation) * warm;
  // after the grade, the ink as given; a black one is the color darkened, before the grade or after it (both are linear)
  if (outline > 0.0) {
    color = mix(color, ink, clamp(outline * outlineAt(uv, c, pixel), 0.0, 1.0));
  }
  out_FragColor = vec4(clamp(color, 0.0, 1.0), sceneColor.a);
}
