// Clouds from a map of the rain, raymarched for one pixel of each block of 4 x 4 at each frame, in
// a texture of a quarter of the resolution, CloudsResolve.glsl building the full resolution from
// them over the frames: the light they scatter toward the camera, the share of the scene still seen
// through them, and how far they are, along the pixel's view ray. They
// fill a slab about the cloud base where the map has rain: a deck over drizzle, towers up to the
// cloud top over the heaviest rain, their bases and tops uneven, shaped by billows of noise
// that repeats in world coordinates, read from a texture made once (cloud-noise.js): wispy over
// light rain and solid over heavy rain, with details eroding their edges, not their cores. The sun lights them through a few
// samples toward it, with a silver lining toward it, its light scattered more than once brightening
// their cores, and the sky lights them, brighter at their top; the light on their top reaches
// their lower parts scattered many times, through as much cloud as the shadow map finds above
// them: an overcast is gray from below, lighter under its thin parts, and white from above. The steps are short near the camera and longer with the distance, so
// a camera inside a cloud is in its fog; across the empty air they are four times as long, and short
// again in the clouds, lit only there. Precipitation, activated after them, draws the rain's haze
// over them. Needs clouds.js's SHADER_CONSTANTS, EyeFromDepth, Hash, Height, CloudsSlab,
// WeatherMap, CloudsDensity, CloudsShadow, Fog, Phase, CloudLight and RainHaze.
precision highp sampler2D;
uniform sampler2D depthTexture;
// the highest rain around each block of the map's pixels, over both maps, from weather-map.js
uniform sampler2D maxMap;
// the frames drawn, for the jitter to change at each of a pixel's marches
uniform float frame;
// the pixel of each block of 4 x 4 marched this frame, and the scene's size in pixels, from
// clouds.js
uniform vec2 frameOffset;
uniform vec2 sceneSize;

// the ray's samples: FINE_STEPS of them from its start to its end, closer near the camera; across
// the empty air a coarse step spans COARSE of them, and where it finds a cloud the march steps
// back to the last empty one and goes on fine, lighting each sample, until EMPTY fine samples in a
// row find none (the cheap and the expensive samples of Schneider 2015): the steps in the clouds
// are short, for their edges to be sharp, and the empty air costs a sample every COARSE. In a
// cloud, a step goes through at most STEP_DEPTH of optical depth, a fraction of a fine step, but
// no shorter than CLOUD_STEP, in meters at the camera and per meter of distance, as Nubis' 3 m plus
// 60 m per 16 km (Schneider 2022), longer for our budget: through thin cloud, a fine step
// integrates alike. At most MAX_SAMPLES: a ray through a cloud is opaque in a few
// hundred meters, EYE_DEPTH's, which the steps follow, and one through a long, thin cloud is
// marched as far as they reach
const float FINE_STEPS = 64.0;
const float COARSE = 4.0;
const int EMPTY = 4;
const int MAX_SAMPLES = 128;
// a coarse sample looks for the clouds' shape this much of its edge wider and without its erosion
// (CloudsDensity.glsl's nearCloud): a coarse step is longer than a small cloud a few kilometers
// away, and would find it in some of a pixel's samples only, a cloud half there until the frames
// average it
const float HULL = 0.25;
// where a fine sample enters a cloud, its surface is found between the sample before and it, by
// halving this many times: a fine step is hundreds of meters a few kilometers away, and a surface
// placed anywhere in it, by the jitter, averages over the frames into one too smooth for the
// details to show. Not behind cloud that hides more than this of what is behind it, where it does
// not show, nor where the sample before is nearer than a step in a cloud
const int SURFACE_HALVINGS = 2;
const float SURFACE_SEEN = 0.5;
const vec2 CLOUD_STEP = vec2(20.0, 0.02);
const float STEP_DEPTH = 0.5;
// the clouds fade out over the last part of the march, past this share of MAX_DISTANCE from where
// the ray enters the slab, so that its end is not an edge
const float FAR_FADE = 0.6;
// below this transmittance, the samples are lit from the shadow map alone
const float CHEAP_LIGHT = 0.8;
// the ray is probed at this many points of the max map before its march, less than a block of it
// apart over MAX_DISTANCE, 5 km for the 4 km blocks of a 1 km map: the march starts where the ray
// drops below the tallest cloud they find, and is skipped where they find no rain, rather than
// spending its steps in the empty air above the clouds (the coverage early-out of Schneider 2015)
const int RAY_PROBES = 8;
// the sun's light through the cloud, sampled at these distances toward it, in meters. Among the
// lobes of a cumulus, at these three, the first within a lobe's width, through the lobes and with
// the extinction of a real cumulus' edge, about 0.01 per meter rather than the deck's EXTINCTION,
// so that a lobe shades the crevice behind it a few tens of meters in; the others and the clouds
// without lobes keep the deck's, for which an overcast from below stays gray rather than
// black and the sunlit lobes near white
const vec2 LIGHT_DISTANCES = vec2(200.0, 700.0);
const vec3 LOBE_LIGHT_DISTANCES = vec3(60.0, 180.0, 500.0);
const float LOBE_EXTINCTION = 0.01;
// in the fair-weather cumulus, the sun's light from the clouds above a point, the shadow map's, sees
// this many times their optical depth: the light sees them with a real cloud's extinction scaled
// down, about 1.3 km of visibility rather than 50 to 100 m, but the light that far
// through a cumulus would light its whole base toward the sun, white. Deeper there, their bases are
// gray under sunlit tops and only their thin edges glow toward the sun; the samples toward the sun
// near the point keep the cloud's own depth, so their sunlit tops and sides stay bright. The rain's
// clouds, a deck lit through its gaps, keep theirs. The factor follows the point lit, as the shadow
// map does not tell the clouds above it apart: a cumulus shaded by a rain tower sees the tower
// deeper too, at the shield's edge
const float SUN_DEPTH = 3.0;
// the sky's light on the clouds at their base and at their top, by day, and the moon's share of it
// at night. By day, their tops see the sky overhead, in the color of Cesium's at its luminance, and
// their bases the sunlight the ground bounces (Hillaire 2016, sec. 5.5.1), less as the sun is lower
// than this sine of its height. Cesium's sky itself, and an albedo of 0.1 to 0.3 for the ground,
// would leave the tops gray: our few samples toward the sun let little of it through
const vec3 AMBIENT_BASE = vec3(0.32, 0.35, 0.40);
const vec3 AMBIENT_TOP = vec3(0.62, 0.66, 0.72);
const float HIGH_SUN = 0.5;
// the sky's light inside a cloud is occluded by its dimensional profile, its height profile times
// its coverage, pow(1 - dimensional_profile, 0.5) (Schneider 2022): bright at its edges and top,
// dark in its core; and by the lack of light from below at its base, in the share of its column's height
// pow(remap(h, 0.07, 0.14, 0.1, 1.0), 0.8) (Schneider 2017): its bases are dark
const vec2 DARK_BASE = vec2(0.07, 0.14);
// the clouds over the heaviest rain absorb this share of the light they intercept, for the
// "foreboding dark clouds" of Horizon Zero Dawn (Schneider 2015)
const float RAIN_ALBEDO = 0.6;
// the sun's light scattered many times inside a cloud, Nubis' multiple scattering (Schneider 2023):
// with this share of the phase's eccentricity, as Wrenninge's second octave (Hillaire 2016, sec.
// 5.8), so more alike in all directions; and through this fraction of the optical depth toward the
// sun, the first away from the sun, the second toward it, Nubis' Remap(sun_dot, 0, 0.9, 0.25, 0.05
// to 0.25), the middle of its range where it reads the depth to the cloud's surface
const float INNER_ECCENTRICITY = 0.5;
const vec2 INNER_EXTINCTION = vec2(0.25, 0.15);
// the silver lining: a narrow lobe toward the sun, the larger of it and the broad phase, this
// eccentric and this strong, max(HG(g), silver_intensity HG(0.99 - silver_spread)) (Schneider 2015):
// thin edges near the sun glow, where the broad lobe's 0.6 lights them a tenth as much
const float SILVER_G = 0.87;
const float SILVER = 0.35;
// the light on the top of the cloud above a point that reaches it scattered many times, which the
// few samples toward the sun miss and which makes an overcast gray rather than black from below:
// CloudLight.glsl's twoStream, less the direct beam that the samples toward the sun carry,
// exp(-tau / mu) along its slanted path, the sun mu high
const vec3 MOONLIGHT = vec3(0.60, 0.63, 0.70);
// at night, the moon lights them from its direction, this much of the sun's light, in the moonlight's
// tint, as it rises above the horizon: by day the sun is their one light, at night the moon
const float MOON = 0.1;

// Henyey-Greenstein's phase function, times 4 pi: 1 for light scattered alike in all directions
float phase(float cosTheta, float g) {
  return 4.0 * czm_pi * henyeyGreenstein(cosTheta, g);
}

// a forward lobe for the silver lining, a weak backward one, their eccentricities scaled
float cloudPhase(float cosTheta, float eccentricity) {
  return max(mix(phase(cosTheta, -0.2 * eccentricity), phase(cosTheta, 0.6 * eccentricity), 0.7), SILVER * phase(cosTheta, SILVER_G * eccentricity));
}

// the march's output, in a texture of 32-bit floats read texel by texel: the light's red and green
// packed as two halves in red, its blue in green, the distance in blue, 0 where the ray meets no
// slab, and the transmittance in alpha; one output, which a post-process stage has, rather than
// two. The green half is kept a normal half, at least 2^-14, so that the float the two make is never
// a denormal a GPU may flush to 0 with the red
vec4 packCloud(vec3 light, float transmittance, float distance) {
  return vec4(uintBitsToFloat(packHalf2x16(vec2(light.r, max(light.g, 6.2e-5)))), light.b, distance, transmittance);
}

// the distance along a ray of a share of its fine steps, 0 to 1, from the start of its segment to
// its end: the steps spaced as its square, short near the camera
float stepDistance(float s, vec2 segment) {
  return segment.x + (segment.y - segment.x) * s * s;
}

void main() {
  // the pixel of the block this texel stands for, marched this frame
  vec2 pixel = min(BLOCK * floor(gl_FragCoord.xy) + frameOffset, sceneSize - 1.0) + 0.5;
  vec2 uv = pixel / sceneSize;
  vec4 eye = eyeAt(depthTexture, uv);
  vec3 direction = normalize(eye.xyz);
  // the sky past the slab: the slab ends its rays
  float sceneDistance = eye.w == 0.0 ? BEYOND_SLAB : length(eye.xyz);
  vec2 segment = slab(dot(direction, up), sceneDistance, slabTop);
  float span = segment.y - segment.x;
  if (span <= 0.0) {
    out_FragColor = packCloud(vec3(0.0), 1.0, 0.0);
    return;
  }
  vec3 directionWC = czm_inverseViewRotation * direction;
  // the clouds' map's coverage, and its tallest type
  float covered = 0.0;
  float highest = 0.0;
  for (int k = 0; k < RAY_PROBES; k++) {
    vec2 uv = mapUv(czm_viewerPositionWC + directionWC * (segment.x + span * (float(k) + 0.5) / float(RAY_PROBES)));
    if (all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)))) {
      vec4 cell = texture(maxMap, uv);
      covered = max(covered, cell.g);
      highest = max(highest, cell.b);
    }
  }
  covered = max(covered, fairWeather);
  segment = slab(dot(direction, up), sceneDistance, cloudTopFor(highest, 1.0));
  span = segment.y - segment.x;
  if (covered <= 0.0 || span <= 0.0) {
    // no cloud seen: the middle of the segment, where a camera inside the slab still moves past it
    out_FragColor = packCloud(vec3(0.0), 1.0, 0.5 * (segment.x + segment.y));
    return;
  }
  float day = daylight();
  // the light they are lit by, the sun by day, the moon at night
  vec3 lightEC = day > 0.0 ? czm_lightDirectionEC : czm_moonDirectionEC;
  vec3 lightWC = czm_inverseViewRotation * lightEC;
  // the phases of the light scattered once and many times: the light is a direction, the angle is
  // the same along the ray
  float cosTheta = dot(direction, lightEC);
  float once = cloudPhase(cosTheta, 1.0);
  float inner = cloudPhase(cosTheta, INNER_ECCENTRICITY);
  float innerDepth = mix(INNER_EXTINCTION.x, INNER_EXTINCTION.y, clamp(cosTheta / 0.9, 0.0, 1.0));
  // the far clouds fade into the sky behind them as Cesium's fog fades the terrain, by its factor at
  // each step's distance: the same aerial perspective on the clouds as on the earth, without which
  // "a visual discrepancy happens at the horizon between clouds and earth" (Hillaire 2016, sec.
  // 5.9.1). The sky toward the view, at least SKY_ELEVATION above the horizon
  vec3 fogColor = skyToward(direction, max(asin(clamp(dot(direction, up), -1.0, 1.0)), SKY_ELEVATION));
  vec3 sun = sunOnClouds();
  // the moon's light fading in as the sun goes on down after daylight() is 0, so that it does not
  // pop on at dusk
  float night = 1.0 - smoothstep(-0.25, -0.1, dot(up, czm_sunDirectionEC));
  vec3 sunLight = day > 0.0 ? sun * day : MOON * MOONLIGHT * night * smoothstep(0.0, 0.1, dot(up, czm_moonDirectionEC));
  // the sky overhead, and the sunlight from the ground, by day; the moon's at night
  vec3 zenith = clearSkyBelow(cloudBase, czm_inverseViewRotation * up, czm_lightDirectionWC);
  vec3 skyAbove = mix(MOONLIGHT, skyHueOf(zenith), day) * czm_luminance(AMBIENT_TOP);
  vec3 groundBelow = AMBIENT_BASE * mix(MOONLIGHT, czm_lightColor * clamp(dot(up, czm_lightDirectionEC) / HIGH_SUN, 0.0, 1.0), day);
  float sunHeight = max(dot(up, czm_lightDirectionEC), 0.0);
  vec3 onTop = lightOnClouds(zenith, day, sun);
  // the angle a pixel of the scene covers: the full resolution is built from the marches
  float pixelAngle = 2.0 / (czm_projection[1][1] * sceneSize.y);
  // a different start along the ray for each pixel, at random, and at each of its marches, one in
  // 16 frames, by the golden ratio (Wolfe 2020): interleaved gradient noise's diagonal pattern
  // would show, each pixel being marched so seldom
  // over a whole coarse step: over a fine one, the coarse samples of all the rays would leave the
  // same heights between them unseen, and cut the clouds there in level slices
  float start = COARSE * fract(hash(pixel) + 0.618034 * floor(frame / (BLOCK * BLOCK)));
  float jitter = fract(start);
  // another one for how far the samples toward the light reach: with the same, the light a pixel
  // averages would depend on where a cloud's surface is between two steps, and stripe the clouds
  // level, a fine step apart
  float lightJitter = fract(hash(pixel + 17.0) + 0.754878 * floor(frame / (BLOCK * BLOCK)));
  // the distance of what the march sees, weighted by the light it hides, for the reprojection
  float distanceSum = 0.0;
  float distanceWeight = 0.0;
  vec3 light = vec3(0.0);
  float transmittance = 1.0;
  float rain;
  float column;
  float dimensional;
  float unused;
  // the fine step the march is at, whether it goes coarse, the empty fine samples in a row, and the
  // fine step a coarse one found a cloud at, which it does not go coarse again before
  float k = floor(start);
  bool coarse = true;
  int empty = 0;
  float found = 0.0;
  // the last step found out of the clouds, none while in one
  float clear = -1.0;
  // the step the march went coarse at, which the fine samples have reached: a coarse sample that
  // finds a cloud does not step back before it; the start of the ray at first, which a cloud found
  // by the first sample is marched from
  float reached = 0.0;
  for (int i = 0; i < MAX_SAMPLES; i++) {
    // with the jitter: a step in a cloud leaves k between two fine steps, and the next sample would
    // be past the end of the segment, behind the scene or out of the slab
    if (k + jitter >= FINE_STEPS) {
      break;
    }
    float s = (k + jitter) / FINE_STEPS;
    float t = stepDistance(s, segment);
    vec3 pointEC = direction * t;
    float h = heightAt(pointEC);
    vec3 pointWC = czm_viewerPositionWC + directionWC * t;
    float footprint = t * pixelAngle;
    float lobes = lobeFade(footprint);
    float lobed;
    float cumulus;
    vec3 details;
    float carve = cloudShape(pointWC, h, footprint, lobes, rain, column, dimensional, lobed, cumulus, details);
    if (coarse) {
      if (!nearCloud(carve, HULL)) {
        clear = k;
        k += COARSE;
        continue;
      }
      coarse = false;
      empty = 0;
      found = k;
      // at the step the fine samples reached, this sample is the next of them
      if (k > reached) {
        k = max(k - COARSE + 1.0, reached);
        continue;
      }
    }
    float density = cloudDensity(carve, details, pointWC, footprint);
    // the surface of a cloud, between the last step out of it and this one in it: the sample moves
    // to the nearest one found in it
    if (density > 0.0 && clear >= 0.0 && transmittance > SURFACE_SEEN && t - stepDistance((clear + jitter) / FINE_STEPS, segment) > CLOUD_STEP.x + CLOUD_STEP.y * t) {
      float before = clear;
      for (int r = 0; r < SURFACE_HALVINGS; r++) {
        float middle = 0.5 * (before + k);
        float sm = (middle + jitter) / FINE_STEPS;
        float tm = stepDistance(sm, segment);
        vec3 middleEC = direction * tm;
        vec3 middleWC = czm_viewerPositionWC + directionWC * tm;
        float hm = heightAt(middleEC);
        float middleFootprint = tm * pixelAngle;
        float middleLobes = lobeFade(middleFootprint);
        float rainM;
        float columnM;
        float dimensionalM;
        float lobedM;
        float cumulusM;
        float densityM = cloudDensity(middleWC, hm, middleFootprint, middleLobes, rainM, columnM, dimensionalM, lobedM, cumulusM);
        if (densityM > 0.0) {
          k = middle;
          s = sm;
          t = tm;
          pointEC = middleEC;
          pointWC = middleWC;
          h = hm;
          footprint = middleFootprint;
          lobes = middleLobes;
          density = densityM;
          rain = rainM;
          column = columnM;
          dimensional = dimensionalM;
          lobed = lobedM;
          cumulus = cumulusM;
        } else {
          before = middle;
        }
      }
    }
    // the light's extinction, and the eye's
    float sigmaLight = EXTINCTION * density * (1.0 - smoothstep(FAR_FADE, 1.0, (t - segment.x) / MAX_DISTANCE));
    float sigma = EYE_DEPTH * sigmaLight;
    if (sigma <= 0.0) {
      clear = k;
      k += 1.0;
      reached = k;
      empty++;
      coarse = empty >= EMPTY && k > found;
      continue;
    }
    empty = 0;
    clear = -1.0;
    float fineDt = span * (2.0 * s + 1.0 / FINE_STEPS) / FINE_STEPS;
    float dt = min(fineDt, max(CLOUD_STEP.x + CLOUD_STEP.y * t, STEP_DEPTH / sigma));
    // the next sample dt farther, the samples spaced as s squared
    k += (sqrt(s * s + dt / span) - s) * FINE_STEPS;
    // the light through the cloud toward it; by day, behind cloud that hides a fifth of what is
    // behind it, from the shadow map alone, whose light reaches the eye dimmed by it (the cheap
    // light samples of Schneider 2015, there past a transmittance of 0.7: alike to the eye, and
    // cheaper). The shadow map is the sun's: by the moon, the samples alone
    bool cheap = day > 0.0 && transmittance <= CHEAP_LIGHT;
    float opticalDepth = 0.0;
    float previous = 0.0;
    // from the two samples to the lobes' three as the point is lobed, the third of the two none long,
    // so that the light does not change in a step where the lobes begin
    vec3 distances = mix(LIGHT_DISTANCES.xyy, LOBE_LIGHT_DISTANCES, lobed);
    for (int j = 0; j < (cheap ? 0 : lobed > 0.0 ? 3 : 2); j++) {
      // jittered as the step, for the samples of neighboring pixels not to band (Hillaire 2016,
      // sec. 5.5.2); without the finest details, which a ray a few hundred meters long toward the
      // light does not see, but for the first among the lobes, which sees the lobes on the lobes
      float distanceToward = distances[j] * (0.75 + 0.5 * lightJitter);
      bool first = j == 0;
      float extinction = first ? mix(EXTINCTION, LOBE_EXTINCTION, lobed) : EXTINCTION;
      float sampleFootprint = first ? mix(FINE_FOOTPRINT.x, max(footprint, FINE_FOOTPRINT.y), lobed) : FINE_FOOTPRINT.x;
      opticalDepth += extinction * cloudDensity(pointWC + lightWC * distanceToward, heightAt(pointEC + lightEC * distanceToward), max(footprint, sampleFootprint), first ? lobes : 0.0, unused, unused, unused, unused, unused) * (distanceToward - previous);
      previous = distanceToward;
    }
    // the samples reach 700 m toward the sun, 500 m among the lobes, a fifth of the way through a deck 1500 m thick under a
    // sun 23 degrees high: the shadow map has the whole way, so where the samples find a thin spot
    // deep in the cloud the sun does not shine through it. Its texels and its four depths are too
    // coarse for the billows near the top of a column, which the samples alone light
    float shadowed = day > 0.0 ? shadowDepth(pointWC) : 0.0;
    float deep = 1.0 - clamp(column, 0.0, 1.0);
    // without the samples, the cloud at the point taken to go on toward the light as far as they
    // reach, so that the top of a column, where the shadow map is not read, is not in full sun
    // in the cumulus, the shadow map's depth beyond what the samples near the point see, the cloud
    // above them, is deeper: the near samples keep the cloud's own depth. For the rain's clouds, the
    // larger of the two
    float near = cheap ? sigmaLight * LIGHT_DISTANCES.x : opticalDepth;
    float sunDepth = mix(1.0, SUN_DEPTH, cumulus);
    opticalDepth = near + sunDepth * max(shadowed * deep - near, 0.0);
    // the light scattered once, then many times, as much as the dimensional profile, the depth into
    // the cloud (Schneider 2023): the light diffusing inside a cloud lights its core, its thin edges
    // stay darker, where an octave of the light scattered once would light both
    float sunThrough = once * exp(-opticalDepth) + inner * dimensional * exp(-opticalDepth * innerDepth);
    float y = clamp((h - cloudBase) / (cloudTop - cloudBase), 0.0, 1.0);
    float ambientOcclusion = sqrt(max(1.0 - dimensional, 0.0)) * pow(mix(0.1, 1.0, clamp((column - DARK_BASE.x) / (DARK_BASE.y - DARK_BASE.x), 0.0, 1.0)), 0.8);
    // the clouds above the point, from the shadow map along the sun's rays, as deep as they are
    // thick: lighter under their thin parts, darker under their thick ones; deep in its column, as
    // toward its top the samples toward the sun and the light scattered inside already carry
    // the light scattered there
    float columnDepth = sunDepth * shadowed;
    float tau = columnDepth * sunHeight;
    float diffuse = (twoStream(tau) - exp(-columnDepth)) * deep;
    vec3 scattered = sunLight * sunThrough + mix(groundBelow, skyAbove, y) * ambientOcclusion + onTop * diffuse;
    float stepTransmittance = exp(-sigma * dt);
    // the light scattered over the step, the integral of the source over it, (S - S T) / sigma_t
    // (Hillaire 2016, eq. 17): the albedo, sigma_s / sigma_t, of what the step intercepts
    vec3 seen = czm_fog(t, scattered * mix(1.0, RAIN_ALBEDO, rain), fogColor, czm_fogVisualDensityScalar);
    light += transmittance * seen * (1.0 - stepTransmittance);
    distanceSum += t * transmittance * (1.0 - stepTransmittance);
    distanceWeight += transmittance * (1.0 - stepTransmittance);
    transmittance *= stepTransmittance;
    if (transmittance < 0.03) {
      break;
    }
  }
  // without a cloud seen, where the ray enters the slab, near what is seen of it from outside
  out_FragColor = packCloud(min(light, vec3(1.0)), transmittance, distanceWeight > 1e-4 ? distanceSum / distanceWeight : 0.5 * (segment.x + segment.y));
}
