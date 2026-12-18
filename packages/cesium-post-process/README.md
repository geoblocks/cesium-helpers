# Cesium Post Process

Screen-space effects for any CesiumJS scene, each one a post-process stage that exists only while the effect is active.

## Installation

```bash
npm i --save @geoblocks/cesium-post-process
```

## Demo

[Demo](https://geoblocks.github.io/cesium-helpers/cesium-post-process.html)

## Usage

Each effect is inactive after construction. Every option is also a property, applied live.

```javascript
import {Color, Rectangle} from '@cesium/engine';
import {AnalogVideo, Clouds, ColorIsolation, DigitalVideo, DroneDisplay, Dufour, Infrared, Jello, LensDistortion, Lightning, MotionBlur, OpenSky, Precipitation, RainRings, SnowLine, SpeedLines, Spotlight, Super8, Technicolor, TiltShift, Toy, ValleyFog, WhiteModel} from '@geoblocks/cesium-post-process';

const snowLine = new SnowLine(viewer, {
  altitude: 2000,  // meters above the ellipsoid where the snow is half covering
  transition: 200, // height of the band over which the snow thins out, in meters
  maxSlope: 50,    // steepest slope that holds snow, in degrees
  coverage: 1,     // opacity of the snow, 0 to 1; at 0 the stage is off
  patchiness: 0,   // 0 to 1: at 1 the coverage is the share of the ground the snow covers, the noise leaving the rest bare
  waterLevel: 564, // meters above the ellipsoid: what lies within a quarter meter of it holds no snow, so a flat lake stays water
  sunDirection: sun, // the direction toward the sun the snow is shaded by, in world coordinates; Cesium's own sun if none
  grain: 90,       // the noise's largest scale, in meters, its finer ones a third and a ninth of it: a few meters for a garden
  sceneLight: 0,   // 0 to 1: how far the snow's brightness is the scene's own, its shadows and its dusk kept; 0 the sun's shading alone
  steepCover: 0.35, // the thin cover the steep slopes keep, as a fraction of the coverage; 0 for none on a building's walls
  origin: position, // the point of the world the noise is laid about; the camera's position when activated if none
  openSky,         // what is open to the sky (below); all of it if none
});
snowLine.active = true;

const valleyFog = new ValleyFog(viewer, {
  top: 1500,       // altitude of the top of the fog, meters above the ellipsoid
  density: 0.005,  // per meter, about 1 / visibility
  softness: 100,   // height of the band under the top over which the fog thins out, in meters
  color: new Color(0.85, 0.88, 0.92, 1),
  lighting: 1,     // 0 to 1: at 0 the color, flat; at 1 tinted by the sky toward the view, with a glow around the sun
});
valleyFog.active = true;

// what the focus effects look at: a position, a function returning one (called every frame, for a
// moving target), or undefined for what is in the middle of the screen
const focus = () => marker.position;

const spotlight = new Spotlight(viewer, {
  focus,
  power: 1,      // brightness of the light, 1 for the searchlight: the pool and the beam scale with it
  radius: 200,   // radius of the pool of light on flat ground, in meters
  softness: 0.5, // width of the penumbra, as a fraction of the radius
  darkness: 0.8, // darkening and desaturation outside the light, 0 to 1
  beam: 0.25,    // brightness of the beam in the air, 0 to 1
  beamAnisotropy: 0.4, // Henyey-Greenstein asymmetry of the haze, 0 to 1: brighter looking toward the light
});
spotlight.active = true;

const precipitation = new Precipitation(viewer, {
  intensity: 0.5,  // how hard it rains or snows: share of the drops or flakes shown, their opacity and the haze, 0 to 1
  snow: 0,         // share of the precipitation that is snow: 0 rain, 1 snow, sleet in between
  wind: 10,        // tilt of the fall from the vertical, toward the east, in degrees
  speed: 1,        // speed of the fall, 1 at its terminal velocity: 9 m/s for the drops, 1 m/s for the flakes
  cloudBase: 2500, // altitude of the cloud base, in meters above the ellipsoid: the precipitation falls below it
  map: {           // where it rains, or undefined for everywhere: an image whose red channel is the local intensity,
    image: canvas, // 0 to 1, north up over a rectangle of longitudes and latitudes, 0 at its edges
    rectangle: Rectangle.fromDegrees(5.96, 45.82, 10.49, 47.81),
  },
});
precipitation.active = true;
// the rain turns to snow, animatable
precipitation.snow = 1;

const rainRings = new RainRings(viewer, {
  intensity: 0.5,    // the share of the cells that have a drop, 0 to 1
  cell: 2,           // size of a cell, in meters: one drop in each
  reach: 0.35,       // how far a ring grows on the ground, in meters
  waterLevel: 372,   // height of the water above the ellipsoid, in meters, where the rings are wider and slower; undefined for none
  maxSlope: 30,      // steepest slope that takes a ring, in degrees
  color: new Color(0.31, 0.39, 0.5, 0.6), // slate on a light ground, pale on a dark one; the alpha is how strongly it shows
  origin: position,  // the point of the world the cells are laid about; the camera's position when activated if none
  clock: () => performance.now() / 1000, // the time the rings run by, in seconds; one that stands still keeps them still (less motion)
  openSky,           // what is open to the sky (below); all of it if none
});
rainRings.active = true;

const clouds = new Clouds(viewer, {
  map: precipitation.map, // where it rains, as Precipitation's map; undefined for no clouds
  cloudBase: 2500,        // altitude of the cloud base, in meters above the ellipsoid
  cloudTop: 9000,         // altitude of the highest tops, over the heaviest rain; 1500 m thick over drizzle
  density: 1,             // scale of the clouds' opacity
});
clouds.active = true;
// the map's intensity at the camera when it is inside the clouds, 0 to 1
clouds.localDensity;

const lightning = new Lightning(viewer, {
  intensity: 0.5,  // how active the storm is: strikes at random, up to one every 2.5 seconds at 1
  cloudBase: 2500, // altitude of the cloud base, in meters above the ellipsoid: the channels start there
  radius: 5000,    // how far from the camera the strikes land, in meters
  inFront: false,  // land the strikes within 30 degrees of where the camera looks, not all around it
  map: precipitation.map, // where it rains, as Precipitation's map: the strikes land on heavy rain, around what the camera sees
});
lightning.active = true;
// the foot of each new strike on the ground, to play its thunder for example
lightning.strikeEvent.addEventListener((ground) => console.log(ground));

const toy = new Toy(viewer, {
  light: 0.22,            // how much brighter a convex edge gets, the depth bending outward
  shade: 0.18,            // how much darker a concave one
  bevel: 0,               // the edges' bevel in meters, their light fading over it close up, as molded plastic's; 0 for a pixel
  outline: 0.4,           // how much of the ink the silhouettes' outline takes, a pixel wide; 0 for none
  ink: Color.BLACK,       // the outline's color: black, a darker shade of each surface's color
  jump: 20,               // how far the depth jumps, in pixels' sizes, to be a silhouette, not a crease; lower close up, a chair's foot not lit
  saturation: 1.04,       // the colors' saturation, 1 to keep it
  warm: [1.03, 1, 0.95],  // a factor each of red, green and blue
  sky: [Color.fromCssColorString('#fbf1e4'), Color.fromCssColorString('#e9d3bc')], // a gradient for the sky, top to bottom; omit to keep it
});
toy.active = true;

// or, in Toy's place, an architect's white model: a Toy with another grading, its options all taken
const whiteModel = new WhiteModel(viewer, {
  saturation: 0,          // the colors' saturation: 0 for white, above it an accent's hue kept
  values: [0.35, 0.97],   // the darkest and the lightest values, the scene's black and white pressed between them
  poche: 0.1,             // the value under which a color keeps it, a section's solid black; 0 to press every color
  matte: 0,               // how much of a value is the studio's lights' on the surface, not the color's own; 1 for a clay render
  warm: [1, 0.995, 0.985], // the plaster's tint
  occlusion: 0.35,        // how much darker the surfaces get where they meet, in a corner or at a wall's foot; 0 for none
  radius: 1.5,            // how wide the corners' shadow is, in meters, 48 pixels at the most
  outline: 0.25,          // a fine outline
  sky: [Color.fromCssColorString('#dcdedd'), Color.fromCssColorString('#f3f3f1')], // a pale gray gradient, lighter toward the horizon
});
whiteModel.active = true;

// or, in Toy's place, the Dufour map's hachures
const dufour = new Dufour(viewer, {
  spacing: 3.5,       // the strokes' spacing on the screen, in pixels
  strokeLength: 14,   // a stroke's length between its breaks, in spacings, on average
  weight: 1,          // 1 for Lehmann's scale stretched for the Alps: the ink's share grows with the slope, all of it at 60 degrees
  oblique: 0.8,       // how much thinner the strokes facing the north-west light, and thicker away from it, 0 to 1
  flatSlope: 4,       // the slope under which the ground is left blank, in degrees
  outline: 0.8,       // how dark the silhouettes' outline; 0 for none
});
dufour.active = true;

const tiltShift = new TiltShift(viewer, {
  focus,
  range: 0.3,      // width of the sharp band, in factors of two of the focal distance (an orthographic camera: shares of the view's height)
  blur: 4,         // blur away from the focus, the sigma of Cesium's blur stage; 0 for none
  saturation: 0.3, // color and contrast boost of miniature photographs, 0 to 1
});
tiltShift.active = true;

const motionBlur = new MotionBlur(viewer, {
  strength: 1,      // fraction of the exposure, 0 to 1
  exposure: 1 / 24, // exposure time, in seconds: 1/48 is the 180 degree shutter of film
});
motionBlur.active = true;

const speedLines = new SpeedLines(viewer, {
  focus,
  strength: 1, // zoom blur toward the focus and streaks radiating from it, 0 to 1
});
speedLines.active = true;

// the colors
const colorIsolation = new ColorIsolation(viewer, {
  hue: 0,        // hue kept in color, in degrees: 0 red, 60 yellow, 120 green, 180 cyan, 240 blue, 300 magenta
  range: 60,     // half width of the hues kept, in degrees
  strength: 1,   // how gray the rest turns, 0 to 1
});
colorIsolation.active = true;

const infrared = new Infrared(viewer, {
  strength: 1,   // black and white infrared film: bright foliage, dark sky and water; 0 to 1
});
infrared.active = true;

// the film looks: one or the other, or Technicolor under Super 8
const technicolor = new Technicolor(viewer, {
  strength: 1,     // how far from the original colors, 0 to 1
  aspectRatio: 0,  // width over height of the visible frame, black bars around it; 1.37 is the Academy ratio; 0 for none
});
technicolor.active = true;

const super8 = new Super8(viewer, {
  fade: 0.5,         // faded colors: less saturation, lifted blacks, a warm cast; 0 to 1
  halation: 0.5,     // warm glow bleeding around the highlights, 0 to 1
  grain: 0.15,       // film grain, 0 to 1
  weave: 1.5,        // drift of the picture in the gate, in CSS pixels
  flicker: 0.08,     // change of brightness from frame to frame, 0 to 1
  lightLeaks: 0.5,   // warm light leaks along the edge, 0 to 1
  aspectRatio: 4 / 3, // width over height of the frame, with rounded corners; 0 for the whole canvas
});
super8.active = true;

// the drone camera
const lensDistortion = new LensDistortion(viewer, {
  distortion: 0.5, // barrel distortion of a wide-angle lens, 0 to 1
  vignette: 0.5,   // darkening of the corners, 0 to 1
});
lensDistortion.active = true;

const jello = new Jello(viewer, {
  amount: 0.1,   // shake of the camera, whose rolling shutter makes straight edges wobble, 0 to 1
  frequency: 30, // vibration, in Hz
});
jello.active = true;

const droneDisplay = new DroneDisplay(viewer, {
  opacity: 1, // ArduPilot's HD OSD: horizon, mode, heading, altitude, speeds, battery, link, throttle; 0 to 1
});
droneDisplay.active = true;
droneDisplay.rxLoss = true; // failsafe while the control link is lost: RTL, and FAILSAFE blinking
const {takeoff} = droneDisplay; // what the altitude and the battery count from, reset on activation: set it back to keep a flight across a deactivation

const analogVideo = new AnalogVideo(viewer, {
  noise: 0.5,         // grain, 0 to 1
  interference: 0.15, // how weak the signal is: streaks, lost color, a washed-out picture, sync tears; 1 for no signal, the receiver's snow
});
analogVideo.active = true;

// or, instead of the analog video
const digitalVideo = new DigitalVideo(viewer, {
  breakup: 0.5, // how often and how badly the signal breaks up into macroblocks, 0 to 1
});
digitalVideo.active = true;
super8.grain = 0.3;
super8.destroy();
```

What is open to the sky, for `SnowLine` and `RainRings`, is an `OpenSky`: at the nodes of a grid laid in a frame of the world, the height of the highest surface that stops the rain (the cover) and of the highest of all (the ceiling). The effects then lay snow and rings only on what is neither under a cover, such as a deck under a roof, nor over the ceiling, such as the top of a cloud or of a model left out of the grid. What the rain falls through counts only in the ceilings: a tree's crown keeps its snow and so does the ground under it. Outside the grid everything is open. One grid serves both effects; destroy it after them.

```js
const openSky = new OpenSky({
  covers,                // Float32Array, the highest surface that stops the rain at each node, in the frame's meters, row by row from the lowest y; -Infinity where nothing lies
  ceilings,              // Float32Array, the highest surface of all at each node, crowns included; the covers if none
  columns: 400, rows: 300, // the nodes along x and along y
  extent: [x0, x1, y0, y1], // the first and the last nodes' places, in the frame's meters: a node's step a fraction of a meter
  frame: modelMatrix,     // the grid's frame in the world, x and y across, z up
});
```

### Shader chunks

`EyeFromDepth` is the GLSL chunk the depth-based effects prepend to their fragment shaders: `vec4 eyeAt(sampler2D depthTexture, vec2 uv)` gives a pixel's eye coordinates from the depth texture, with `w` 0 for the sky, with or without a logarithmic depth buffer. It is exported for effects of your own, and for `@geoblocks/cesium-flyto`'s depth of field.

`Height`, prepended after it, gives heights above the ellipsoid: `float heightAt(vec3 eye)` of a point in eye coordinates, relative to the camera so that single precision keeps it to the centimeter, and `vec2 belowHeight(vec3 rayEnd, float height)`, the part of the ray from the camera to a point below a height, as shares of it. Its uniforms, the camera's height, the local up direction and the Earth's radius, come from `heightUniforms(scene)` in double precision:

```js
import {EyeFromDepth, Height, heightUniforms} from '@geoblocks/cesium-post-process';

const stage = new PostProcessStage({
  fragmentShader: EyeFromDepth + Height + myShader, // myShader calls eyeAt and heightAt
  uniforms: {...heightUniforms(scene), myUniform: () => value},
});
```

`Normal`, also prepended after `EyeFromDepth`, gives a pixel's normal in eye coordinates from the depth of its neighbors, facing the camera: `vec3 normalAt(sampler2D depthTexture, vec2 uv, vec3 center, float distance)`, with `center` the pixel's eye coordinates and the neighbors `distance` pixels away, on each axis the nearer side so that the scene's edges do not bend it; and `vec3 smoothNormalAt(sampler2D depthTexture, vec2 uv, vec3 center)`, averaged over two distances so that the terrain's flat triangles blend into a smoother surface. It needs no uniforms.

`acquireFrames(scene, rate)` and `releaseFrames(scene, rate)` share the animated effects' render clock with an effect of your own: while a rate is acquired, the scene renders at the highest rate acquired, also with `requestRenderMode`, from one timer for the scene rather than one for each effect, whose render requests would not line up and would add up. An `Effect` that animates as long as it is active sets `frameRate_` instead; acquire a rate yourself when it animates only part of that time (as `RainRings` does while it rains), and release the same rate when it stops.

`localFromEye(frame, viewMatrix)` gives the matrix from the eye's coordinates to a local frame (such as `FixedFrameTransforms.eastNorthUpToFixedFrame(origin)`), made in double precision, for a shader that lays a pattern over the ground: `(localFromEye * vec4(eye.xyz, 1.0)).xy` is the pixel's place in meters, to the millimeter, where the world coordinates would step by half a meter.

### Names

Every effect takes a `name` option, its stage's (the outermost composite's): `scene.postProcessStages.getStageByName(name)` finds it while the effect is active, for a script or a test that reads or turns off one stage rather than counting them. Without one, Cesium names it. Two active effects of one scene need different names.

### Order of the effects

Cesium runs the stages in the order they are added and cannot insert one elsewhere. Activate the effects in this order: `SnowLine`, `ValleyFog`, `Spotlight`, `Clouds`, `Precipitation`, `RainRings`, `Lightning`, `Toy`, `WhiteModel` or `Dufour`, `TiltShift`, `MotionBlur`, `SpeedLines`, `ColorIsolation`, `Infrared`, `Technicolor`, `Super8`, `LensDistortion`, `Jello`, `DroneDisplay`, `AnalogVideo` or `DigitalVideo`. The snow is then under the fog, the clouds behind the rain and the lightning in front of them, the rain or the falling snow and the rings where the rain lands in the scene, the lens effects apply to the whole scene, and the film looks apply to everything, their black bars included. The drone camera comes last, in the order of a real one: its lens bends the picture, its sensor reads it with the jello of its shake, its display is drawn over the picture and stays straight, and the video signal, analog or digital, disturbs both. To activate an effect later, deactivate and activate again the active effects that come after it.

### Notes

`WhiteModel` is the look of an architect's plaster model or white render: the colors turned to their value and pressed into a narrow range of whites, so the light and the shapes alone tell the surfaces apart; lower `values` for more contrast, a `saturation` above 0 to keep an accent (the project in a color, the context white). The darkest colors, under `poche` (a tenth by default), keep their value, fading into the whites about it: a section's poché stays solid black; give 0 if deep shadows or a dusk scene should stay gray. With `matte` at 1 the values are no longer the scene's but a studio's lights' on the surfaces, as a modeler's viewport or a clay render: the textures, the poché and the scene's own light are gone, each face a flat value by the way it turns (its normal from the depth, `Normal`'s, across the nearer of its neighbors each way, 4 more reads of the depth), under the lights of Blender's solid viewport on its gray (the four lights of `workbench_get_world_lighting`, each wrapped and summed in linear values, without its highlights), the key from above the viewer's left shoulder, all turning with the view: about 0.63 for a face toward the viewer, 0.26 for a wall turned to the right, 0.2 turned down; `values` press these as the scene's, so `[0, 1]` gives Blender's gray clay and the default a plaster under the same lights, and a `saturation` above 0 still keeps the colors' hue. An accent's hue is scaled down rather than clipped where a channel would pass 1. It is a `Toy` with another grading and shares its edges, found in the depth (`DepthEdges`, a shader chunk both prepend): the creases lit and shaded, the outline on the near side of a jump. Where surfaces meet it adds an occlusion, the Alchemy ambient obscurance ("The Alchemy Screen-Space Ambient Obscurance Algorithm", McGuire et al., HPG 2011): each pixel's normal from the depth's slopes, then the share of 12 samples on a spiral in a disc of `radius` meters that rise above its surface, each the more as it rises steeper and none beyond the radius, the spiral turned from pixel to pixel. A corner's foot gets about a half, a flat floor none. Zoomed out, when the disc is under a few pixels wide, the occlusion fades out: its samples would fall within the depth's noise. Each pixel then reads the depth about 20 times. For the whitest model, give the scene's materials light colors too: the grading keeps their differences in value.

`Dufour` draws the terrain as the hachures of the Dufour map (1845-1864), black ink on white paper: strokes down the steepest slope, each a straight line broken every `strokeLength` spacings or so, its breaks staggered from the next stroke's, so that no line runs across them. A stroke covers more of the spacing as the slope is steeper, on Lehmann's scale (1799) stretched for the Alps, the ink's share growing from none on the flat to all of it at 60 degrees rather than his 45, but never more than 45 % of the spacing, so that the paper shows between the strokes, and more on the slopes away from a light from the north-west, as Dufour's: the steep ground and the slopes in the shade are darker, the flat ground under `flatSlope` is blank, the strokes fading in over 2 degrees above it, so that the terrain's slightly tilted triangles do not show as patches. The slope comes from the depth's normals, averaged over 4, 12 and 24 pixels, and the way down from one averaged wider, over 32 pixels, snapped to one of 12 directions, the two nearest blended over a narrow band: the strokes are straight and parallel on a slope rather than turning with each pixel's normal, which drew swirls close up. The strokes are fixed to the ground, in a frame of east and north on the ground below the camera, which follows it once it has moved 20 km, where the strokes jump. Their spacing is a power of two of meters, chosen for each direction from the ground a pixel covers across its strokes, far more than its width where a slope is seen at a grazing angle, the next power faded in as they grow closer than `spacing` pixels: they stay about as far apart on the screen at any distance and angle; where they still grow too close to tell apart, they fade to the share of the paper they cover. The lakes, flat, are left blank.

`ColorIsolation`, `Infrared`, `Technicolor` and `Super8` work on display colors, after Cesium's tone mapping. `ColorIsolation`, `Infrared` and `Technicolor` follow prod80's [ReShade shaders](https://github.com/prod80/prod80-ReShade-Repository) (MIT). `Technicolor` imitates the three-strip process: the scene is split into red, green and blue records, each printed with its complementary dye, which gives its dense, saturated primaries. `Super8` blurs the highlights into a red-orange halation, as light scattered back through the film base, draws its grain as clumps a few pixels wide that differ slightly between the dye layers, and moves at 18 frames per second (grain, weave and flicker change with each film frame, light leaks drift slowly), so while it is active the scene renders 18 times per second, also with `requestRenderMode`.

`MotionBlur` blurs each pixel along its motion on the screen since the previous frame, over the exposure time, with the depth-weighted gathering of "A Reconstruction Filter for Plausible Motion Blur" (McGuire et al., I3D 2012). Only the camera moves: each pixel's motion follows from its depth and the previous frame's view, written once per pixel into a velocity buffer at half resolution rather than recomputed for each sample, and the samples are weighted by depth so that near terrain and far ridges or sky do not smear into each other. Without the paper's neighborhood velocity pass, a pixel only gathers along its own motion: the blur of moving terrain does not spill over a background that does not move, such as the sky, and its outline stays sharp there. The exposure is scaled by the time between frames, so the blur is the same whatever the frame rate; after a pause in `requestRenderMode`, that time is taken as at most a tenth of a second. At strength 0 its stage is disabled.

`LensDistortion` keeps the corners of the picture in place and magnifies its middle, so it keeps filling the screen; at distortion 0 and vignette 0 its stage is disabled. `DroneDisplay` imitates the OSD of a fixed-wing plane flying ArduPilot on an HD video system, as seen in combat drone footage: 50 columns and 18 rows of 12 x 18 character cells, as large as fits the screen, with the readouts near its edges, in the blocky white glyphs of an analog chip with a black outline, some of them in color. Its artificial horizon follows ArduPilot's `draw_horizon`: 9 dots of 2 x 2 pixels, moved by the camera's pitch (at most 20 degrees, a row per 5 degrees) and tilted at the angle of its roll, each at one of 9 heights in its cell, or past 45 degrees of roll one per row at one of 9 places across it; upside down, it blinks. It is a symbol rather than a line on the real horizon. Around it: the flight mode, FBWA, top left; the heading, top middle; top right, a link bar, green, orange then red as the link quality drops, and a battery symbol filled in green in 7 steps as a 3S battery drains, over 40 minutes at the cruise throttle and faster above it, and its voltage, sagging under the throttle's load; on the right, the altitude since the display turned on under a mountain with a green dot, the vertical speed with one or two green arrows, and the throttle; and the air speed at the bottom, after its pale blue label. The heading, the altitude and both speeds are the camera's, the speeds smoothed over about half a second (the air speed is its speed over the ground, without wind); the link quality is made up, and the throttle holds a cruise of 70 %, 5 % more per m/s of climb and less diving, which drains the battery. With `rxLoss`, the display is in failsafe: the mode turns to RTL, the link bar to red, and the FAILSAFE warning blinks red twice per second below the middle. The glyphs are drawn here, not copied from a font. `AnalogVideo` follows ntsc-rs's chroma lowpass and delay and its ringing, on a picture sampled at PAL's 576 lines of about 720 samples, and the recordings of analog FPV drones flying low and crashing: as the signal weakens, the color goes first (from an interference of about 0.4), the picture washes out toward a cold white and fills with colored streaks, short dashes along the video lines; the receiver loses the sync for two frames now and then, up to 1.5 times per second, and the picture tears into a white band with black below; at 1 there is no signal, and the receiver shows its own dark snow of streaks, the picture and the display gone. The picture moves at 25 frames per second, so while it is active the scene renders 25 times per second, also with `requestRenderMode`.

`Jello` follows the readout pass of [Readout](https://github.com/stoatworks-labs/readout) (MIT): the sensor reads its rows over 20 ms, so each row sees the camera at a different moment of its shake, a few sinusoids in x, y and rotation whose phases are computed in double precision on the CPU; the picture is magnified slightly so that its edges do not show; at amount 0 its stage is disabled and the scene is not rendered for it. `DigitalVideo` breaks the picture at random into 16 pixel macroblocks, each rebuilt from its corners with fewer colors as a codec that has thrown its detail away, some displaced, with strips shifted sideways and the colors split as in three.js's DigitalGlitch, and sometimes a short black screen; without the previous frames, it cannot freeze the picture. Both move, so while one is active the scene renders 30 times per second, also with `requestRenderMode`. Together, the animated effects (`Super8`, `AnalogVideo`, `Jello`, `DigitalVideo`, `Rain`) share one render clock per scene: the scene renders once per frame of the fastest of them, not once for each.

`SpeedLines` draws new streaks, 24 times per second, only when the scene renders: it does not render the scene by itself, so the streaks move while the camera does, or with any animation that renders the scene. At strength 0 its stage is disabled and costs nothing.

`Precipitation` follows the composite rainfall of ATI's ToyShop ("Artist-Directable Real-Time Rain Rendering in City Environments", Tatarchuk 2006): several layers of drops 2 to 16 m away in one full-screen pass, nearer ones larger, faster and more opaque, each hidden behind what is nearer than it. The rain veils the distance in a haze whose extinction follows the measured law of the rain, 0.1 per km of clear air plus 0.11 R^0.85 per km at R mm/h (Montero-Martinez et al. 2025), intensity 1 being 10 mm/h under a square root: from 39 km of visibility at intensity 0 to 4.4 km at 1. The rain's extinction drifts in bands 40 % around its mean, with the shafts' noise (Wronski 2014), and the clear air's thins out with the height, integrated in closed form (Quilez), so the valleys are hazier than the ridges. The rain has no color of its own, so the haze is the light it scatters toward the eye: the clear sky of Cesium's atmosphere at the horizon, warm toward the sun and blue away from it, turning to the gray of an overcast sky, three times brighter overhead than at the horizon (CIE 2003) and darker as it rains harder at the camera, and the sun's forward glow through thin clouds; with `Clouds` in the scene, the rain is under them and takes their light instead, the sun and the sky on their top as much as reaches their base, half of it under a deck (the two-stream transmission of an optical depth of 10) and all of it where their shadow map lets the sun's beam through, so the haze is as dark as the cloud behind it, lighter under its thin parts, with the sun's glow through their gaps, for shafts of light through the haze, lit at night in a moonlit blue as `ValleyFog`'s fog, and in shafts of heavier rain hanging below the cloud base: patches of noise fixed to the ground, more of them as it rains harder, slanting with the wind, thinning out into the clouds and drifting with it, sampled 12 times along each view ray up to 20 km, in a pass at an eighth of the resolution, blurred at that resolution: they are kilometers wide and soft, and a 64th of the pixels is enough for their raymarch. That pass also finds the extinction along each ray and the share of it in the rain, and the haze's length below the cloud base is taken at each pixel from its depth, so ridges keep a sharp outline against what is behind them. Above the cloud base, no drops fall around the camera. The wind comes in gusts, which sway the fall and the shafts, and the drops waver in them. The drops refract the haze's light, biased toward white as film crews add milk to the water for rain that shows: they show over dark terrain and fade into a bright sky. While it is active, the sky is overcast: the scene's shadows are off, restored when it is deactivated, and the ground and what stands on it are half as bright, dimmed in its pass rather than by the scene's light, whose intensity Cesium caps at 1 for the globe, so that halving the default sun's 2 would change nothing; with `Clouds` in the scene, their shadow dims it instead, where they are. The drops are laid out on the sphere of view directions, in Mercator coordinates around the direction they fall toward, where each layer is a regular grid, without a texture: the streaks fall down the screen at the horizon and radiate from below the camera when it looks down, rather than falling parallel to the ground as on a screen-aligned layer. The shafts and the haze are over the part of each view ray below the cloud base, where it rains, so from far above a pixel shows the rain in the column under it. With a `map`, the shafts and the haze are sampled from it along that part, in the shafts' pass, so a rain cell is seen from outside through them, and the drops, the dimmed scene and the shadows follow the map's intensity at the camera, read on the CPU, below the cloud base: above it, the sun shines; the map is sampled bilinearly, so the rain fades in over a pixel of it. The drops follow the camera's rotation but not its motion. The streaks are the drops' motion over a 1/30 s exposure, so while it is active the scene renders 30 times per second, also with `requestRenderMode`; at intensity 0 its stage is disabled and the scene is not rendered for it. The haze reads Cesium's clear sky from a table of 65 colors drawn at each frame, toward the horizon by azimuth from the sun and overhead, rather than computing it twice at each pixel, which took about 6 ms. On an Intel UHD 630 at 1341 x 660, it adds about 2.5 ms to the frame.

Its `snow`, from 0 to 1, turns the rain to snow in one population, so that nothing in between looks like two kinds of precipitation falling together: the drops slow down from 9 m/s to 1 m/s (geometrically, so 3 m/s at 0.5, as in sleet), their streak, the motion over the exposure, shortens until they are round flakes, their thin sharp line grows into a soft flake that flutters across its cell at its own rate, the nearest layer out of focus as in Andrew Baldwin's "Just snow" (Shadertoy), and there are more of them, as there are in a snowfall; the haze goes from the rain's to the snow's, thicker, from 20 km of visibility to 500 m, with lighter shafts and a brighter light the flakes scatter. Each drop is a capsule from a point in its cell to the end of its trail. The cells of the grid are taller than wide in the rain and square in the snow, so that a trail stays within the cell above the pixel's: animating `snow` stretches the whole field smoothly along the fall, and the scroll along the fall is added up from frame to frame, as the speed changes with it. The cost does not depend on `snow`: about 4.3 to 4.8 ms at 1920 x 1024 on an Intel UHD 630, mostly the four layers; the layers' constants are computed once per frame on the CPU, and each pixel first rejects the drops that are nowhere near it. Wang and Wade's precipitation for Flight Simulator 2004 ("Rendering Falling Rain and Snow", 2004) also draws both with one technique. Several may be active at once: the one with the most rain at the camera dims the scene and turns the shadows off, the last one deactivated restores them.

`RainRings` lays the ground out in cells of a local frame, east-north-up about `origin`, and in each lands a drop, as often as `intensity` says, where the cell's hash puts it: a ripple grows from it over about 0.6 s, its radius with the square root of its age, fast then slowing as a ripple's front, fading in over its first tenth and out as it grows, on what is flatter than `maxSlope`, wider and slower where the surface is within a quarter meter of `waterLevel`. It finds the surfaces from the depth, so it rings the ground, the roofs and the water alike and nothing in the air, and tells the slope from the normal rebuilt from the neighboring pixels. The cells are in a local frame with the globe's offset cancelled in double precision on the CPU (`localFromEye`), so they stay where they are as the camera moves and do not step by half a meter with the single-precision world coordinates a shader gets. Its crest is a Gaussian bump shaded by its slope toward the light along the ground, the side facing the light lighter and the other darker, as a crest added to the surface's normal would be lit, so it reads as relief rather than a painted circle, flat once the sun is under the horizon; `color` tints it and sets how strongly it shows. Each pixel sums the rings of its cell and of the neighboring cells a ring can reach it from, so a ring crosses its cell's edge, its crest never reaching past a cell; a pixel too wide, covered or too steep skips them all. A ring across the water's edge changes its pace and reach there: each pixel's own wetness sets them. On an Intel UHD 630 at 1201 x 647, 4 m above the ground, the rings take 3.2 ms of the frame. A ring fades out where a pixel is wider than 8 to 20 cm on the ground, where it would only be a speckle. It renders the scene 30 times a second while active with an intensity, also in `requestRenderMode`. Without an `openSky` it has no sense of what is under a roof: rain does not fall there, and the rings do.

`Clouds` fills a slab above the cloud base from a map of the rain, from which it derives a map of the clouds on the CPU, about 0.3 s for the 1024 x 768 radar map, once for each map: a radar sees the rain rather than the clouds, so the rain is dilated by 5 km and softened over 3.5 km into a cloud shield wider than it, broken over dry ground and full over the rain, and the rain rate sets the clouds' type, dilated round over 4 km and softened over 2.5 km so that a tower's top is a dome rather than the radar's 1 km pixels standing as walls, from a flat deck 1500 m thick over drizzle to towers up to `cloudTop` from 10 mm/h, `remap(log(R), log(0.5), log(10), 0, 1)`, the precipitation turning the map "to cumulonimbus clouds" as in Schneider's "The Real-Time Volumetric Cloudscapes of Horizon Zero Dawn" (2015). It is made in a module worker (`cloud-worker.js`, which a bundler such as Vite bundles from its `new Worker(new URL(...))`), so the page does not stall when the map changes: setting a map costs the page a few milliseconds, the read of its pixels; the clouds keep the previous map until the new one is made, and a map replaced before it was made is dropped; without workers, or if the worker fails to start, the same work runs on the page's thread, with a warning in the console. Vite's dev server pre-bundles dependencies without the worker, so an app served by it should leave the package out of the pre-bundling: `optimizeDeps: {exclude: ['@geoblocks/cesium-post-process']}`. Neither their bases nor their tops are flat: the base of each column rises and falls by 300 m with a 2 km noise and lies up to 250 m lower under the heaviest rain, the noise carving the lowest eighth of the column into an uneven underside; the deck is full up to half its height and thins out to a top that rises and falls by 30 % of its depth with the coverage's noise, higher where the clouds are fuller; the slab the march and the shadow map cover reaches as low and as high. The towers thin out upward in the convective envelope of Schneider's "Nubis, Evolved" (2022), and spreading an anvil near their top, as in his "Nubis: Authoring Real-Time Volumetric Cloudscapes" (2017); the clouds need not stand exactly where the radar saw the rain, only look like clouds, so the map says where and how much and the noise shapes them, as Nubis' low-frequency weather map: it is resampled warped by up to 2.5 km by an 8 km noise, in the worker, so no outline of the radar's survives and the clouds, the max map and the shadow map read the same map; over dry ground and light rain the coverage varies by 60 % with an 8 km noise and 35 % with a 2 km one that is not the billows' (Högfeldt 2016), which breaks the shield into clouds with gaps between them, the heaviest rain falling from closed cloud, from a 256 x 256 square of noise made once that tiles every 64 cells of the map, read once rather than computed at each sample. Their shape is a noise made once on the CPU, about a third of a second for the page, in the same worker, the clouds drawn once it is made: a 64³ cube that repeats every 16 km, with billows of Perlin-Worley noise for the base shape and Worley noise at two finer scales for the details, which erode the edge of the cloud, a few hundred meters wide, across all of it, the lower bound of a remap (Schneider 2022), so that its surface moves by their billows, but not its core, as wisps at its base and billows above; on the upper part of the towers, the 1 km billows with the finest details on them also push the surface out, into cauliflower lobes (Schneider 2022's billowy composite), the decks left flat, fading out from about 8 to 15 km away at 1280 pixels across, where a pixel is marched too seldom to build their shading; and a 32³ cube of Worley noise that repeats every 2 km for the finest details, 62.5 m voxels, read only on the edges and only where a pixel is smaller than 250 m, so far views and the shadow map do not pay for it: on an Intel UHD 630 it adds nothing measurable to the frame. The height profile times the coverage carves the noise rather than scaling it, `saturate(noise - (1 - profile))` (Schneider 2022), so the core stays solid and only the highest billows reach the top, ramping up over a softness that grows with the distance rather than sharpened by a power as in "Nubis Cubed" (2023), which between the march's steps would show as contour lines. It is a 3D texture read with its mipmaps at the footprint of the pixels, and a second, four times larger read of it breaks up the repetition of the tile in far views; the details fade out and the edges soften with the distance, so the far clouds do not alias. The clouds are raymarched for one pixel of each block of 4 x 4 at each frame, a 16th of the pixels, in the order of a Bayer matrix, along each view ray in 64 fine steps, short near the camera and longer with the distance: across the empty air a coarse step spans four of them, looking for the clouds' shape without its erosion and a little wider, so that it does not pass a small cloud by in some samples, and where it finds a cloud the march steps back and goes on fine, the surface it enters found by halving twice between the sample before and the one in it, where a fine step, hundreds of meters a few kilometers away, would leave it too smooth for the details to show, lighting each sample, until four fine samples in a row find none (the cheap and expensive samples of Schneider 2015), in a cloud a step through at most 0.5 of optical depth, but no shorter than 20 m plus 2 % of its distance, as Nubis' 3 m plus 60 m per 16 km (Schneider 2022), at most 128 samples a ray; the eye sees the clouds four times as deep as the light does, about 330 m of visibility in a solid cloud, so their edges are sharp and a ray is opaque within a few hundred meters, which the shorter steps cost nothing measurable for; once a fifth of what lies behind is hidden, a sample is lit from the shadow map alone; and the clouds fade out over the last 40 % of the march, so its end is not an edge: each ray first probes a map of the highest rain around 4 km blocks at 8 points, so the march starts at the tallest cloud it can meet, rather than in the empty air above the clouds, and is skipped where it meets none; each step's light is integrated over it, its start along the ray random for each pixel, over a coarse step, and moved at each of its marches: over a fine step, the coarse samples would leave the same heights unseen for all the rays, and cut the clouds in level slices; the march's light, transmittance and the distance of the clouds it sees, weighted by the light they hide, are packed in one texture of 32-bit floats. A pass at the full resolution builds the clouds from them over the frames, as Schneider's (2015) temporal reprojection: the pixel marched this frame blends its new sample into its history, two fifths of it while the view moves, so that the clouds look alike moving and still, the others take their history, reprojected through the clouds' distance (Sakmary 2022), while the view moves read through a Catmull-Rom filter, so that it does not blur a little more at each frame, and clamped around the fresh samples upsampled to the pixel; while it is still, a pixel's history is read as it is, its n-th sample weighing 1 / n, down to a twentieth, a running mean of its last samples that averages out the march's jitter along the clouds' edges; a pixel the scene uncovers meanwhile (a tile refined, a model gone from in front of the clouds) has no history and takes the fresh samples around it. A pixel whose scene is nearer than where its ray enters the slab has no cloud in front of it, so a ridge keeps its outline against the clouds. The sun lights them through two samples toward it, 700 m at most, three among the lobes, 60, 180 and 500 m away, the first through the lobes with a cumulus' edge extinction of 0.01 per meter, so that a lobe shades the crevice behind it, and deep in a cloud through as much cloud as the shadow map finds on the whole way to it, so it does not shine through a thin spot of a thick deck, with the light scattered many times inside the cloud as Nubis Cubed's (Schneider 2023), as much as the cloud's dimensional profile, through a fifth of the optical depth toward the sun, in a broader phase, so a cloud's core glows and its thin edges stay darker, and a Henyey-Greenstein phase function with a broad forward lobe and a narrow one, its eccentricity 0.87 at a third of the strength, for the silver lining of the thin edges near the sun (Schneider 2015); the sun's light on them takes the hue of its way through Cesium's atmosphere, its Rayleigh and Mie extinction over the air mass at its elevation, three quarters of it, white overhead and warm toward the horizon, as bright as a sun overhead until a few degrees above the horizon, where it dims; the sky lights them in the color of Cesium's sky overhead and the ground from below, less in their core than at their edges and least at their base, the sun and the clear sky on the top of the clouds also reach their lower parts scattered many times, by the transmission of the clouds above them, 1 / (1 + 0.75 (1 - g) tau) in the two-stream approximation less the direct beam, their optical depth read from the shadow map, so an overcast is gray from below, lighter under its thin parts and darker under its thick ones; and the clouds over heavy rain absorb two fifths of their light, so their tops are white from above. At night the moon lights them from its direction, a tenth of the sun's light in a faintly cool tint, as it rises above the horizon, through the same samples toward it and phase function. The far clouds fade into the sky behind them by Cesium's fog factor, by distance as the terrain does, rather than a haze thinning with the height, which would set them apart from the terrain at the horizon. The shadow map holds, across a square around the camera seen from the sun, 80 km wide or four times as wide as the camera is high up to 800 km, fading out toward its edges, the clouds' optical depth from the top of the slab down to each quarter of its height, 512 x 512 texels marched 16 steps each, but for those whose rays meet no clouds, drawn again only when the camera moves a 40th of its width, the clock moves the light by more than a minute or the clouds change, at most 4 times a second: the clouds cast their shadows on the terrain and light `Precipitation`'s haze through their gaps. Seen from far above they are cloud tops; coming down, the camera flies into them and the view turns to fog; activated before `Precipitation`, its drops, shafts and haze are drawn over the clouds, so from below the cloud base they are seen through the rain; from above, `Precipitation` leaves the rain under the cloud base to them, its shafts and haze hidden while clouds are active in the scene. Use the same `map` and `cloudBase` as `Precipitation`. Both crossfade from their `map` to a `nextMap` over the same rectangle and of the same size by `mapBlend`, 0 to 1, as the radar from one hour to the next: one more read of the map for each of its lookups. Without a map there are no clouds but the fair-weather ones. `fairWeather`, 0 to 1, is the coverage of fair-weather cumulus over the dry ground, which a radar does not see, from the same noise: columns as deep as the thinnest deck, 1500 m from the cloud base, profiled as a tower, without its lobes, gathered in fields with clear sky between them by the map's coverage noise, none where it is low, blending into the shield of the rain's clouds, each a cell of the noise's 2 km Worley cells, the rain's clouds' 4 km billows making sheets of them, flat at its base and a dome above, the bright, separate puffs of a day without rain. The sun reaches through the cloud above a point of theirs, beyond what its samples near the point see, as through a few times its optical depth, and the light the sky and their top scatter down to them as well: the light sees the clouds with a real cloud's extinction scaled down, and the light through that would light a cumulus' whole base toward the sun, white; deeper, their bases are gray under sunlit tops and only their thin edges glow toward the sun, the samples near the point keeping their sunlit sides bright, while the rain's clouds keep theirs. Every view ray through the slab is then marched: on an Intel UHD 630 at 1280 x 709, at 0.3, the clouds take about 4.2 ms seen from 6 km, above the cumulus, and 6.4 ms from among them (the weather demo's `bench.measure()`). The weather demo sets 0.3. The clouds stand still where the map puts them; they move with the map's crossfade to its `nextMap`. After the camera or the clouds change, or the clock moves the light by more than a minute, the scene renders at 30 frames per second until it has eight samples of each pixel, about four seconds, for the accumulation to settle, also with `requestRenderMode`, then rests; a clock playing at its own pace, and a `mapBlend` moving with it by less than a 60th, change nothing between frames, the running mean following them. Each ray is marched at most 40 km into the slab: farther, a grazing ray's steps would be longer than the billows and the clouds on the horizon would turn to streaks. On an Intel UHD 630 at 1280 x 709, measured by the GPU's timer queries (the weather demo's `bench.measure()`), over scattered showers, they add about 13 ms to the frame seen from 520 km above, 4.3 ms at an angle from 6 km, 7.5 ms at the height of the clouds and 3.2 ms from below them; drawing the shadow map again, while the map crossfades, adds no more than a few milliseconds to those frames.

`Lightning` draws cloud-to-ground strikes at random around the camera, or in front of it with `inFront`, on the ground, so that they stay where they are as the camera moves, and, with a map, only on heavy rain, more surely as it is heavier, from about 2.5 to 8 mm/h, within the radius or as far from the camera as it is high, up to 150 km. Each is a channel from the cloud base to the ground that wanders to either side, by noise of the position along it in four octaves, linear between random values so that it is straight segments with sharp turns, with branches that leave it downward at an angle, wander the same way and fade toward their ends. It is drawn over the picture in screen space, with a hot core in a halo, at least a pixel and a half wide: the channel is centimeters wide, and would vanish at its true width a thousand meters away. The distance to it is a function of the position along the line, a few noise lookups for each channel, not a polyline for each pixel. It is hidden behind nearer terrain. Seen from above the cloud base, the channel is hidden in the cloud, and the flash lights the cloud over the strike from inside: a glow 4 km wide, 1500 m above the cloud base, following the flicker of the strokes. It follows the lightning flash as it is described in Rakov and Uman's "Lightning: Physics and Effects" (2003): 2 to 4 return strokes tens of milliseconds apart down one channel, the first the brightest, with a dimmer current between them keeping it lit, and a flash that follows their flicker: it lights each pixel in proportion to its own color, less with its distance to the foot of the strike, and the sky toward the cloud above it. The core is white and the halo and the flash are blue with a violet cast: the channel is a plasma of about 30000 K, whose light is mostly the lines of nitrogen, with the hydrogen line of the water in a storm's air adding red (Kieu et al., "High-speed spectroscopy of lightning-like discharges", 2021). A far strike turns yellow, then red, as the scattering of the air takes the blue out of its light (an extinction that goes with the wavelength to the minus 4), and its flash tints the sky warm. Up to four strikes are active at once, each over after a second. The strokes flicker, so while it is active the scene renders 30 times per second, also with `requestRenderMode`; at intensity 0 its stage is disabled and the scene is not rendered for it. Without a strike the pass costs nothing measurable, and the flash alone as little: the cost is the channel, each pixel near it computing its distance to the line and to the branches, whose constants come from the CPU once for each strike, and pixels farther than the channel's reach skip it. On an Intel UHD 630 at 1070 x 611, a strike on the screen adds about 2.3 ms to the frame while it lasts, a few tenths of a second, and four at once about 3.8 ms; the cost goes with the area around the channel, so about three times that at 1920 x 1024. It does not dim the sky itself, so it goes with `Precipitation`, which does.

`Spotlight`'s beam in the air is raymarched, as Killzone Shadow Fall's volumetrics (Valient, SIGGRAPH 2014), in a pass at half the resolution: 8 samples along the part of each view ray inside the cone, found analytically, dithered per pixel, each weighted by the cone's penumbra, the dust, the inverse square from the light softened around it and the extinction of the haze so far, then scattered toward the camera with a Henyey-Greenstein phase of asymmetry `beamAnisotropy`. A 3 x 3 blur at that resolution, weighted by the scene distance, smooths the dither out, and the full resolution takes the four texels around each pixel, interpolated where they are at its distance, else the nearest in distance, so that the haze stops at the ridges in front of it rather than spilling onto them; the half-float texture holds the log2 of the distance. On an Intel UHD 630 at 1920 x 1080, the beam costs about 1.9 ms, from 5 ms at full resolution with 16 samples. It holds from any viewpoint, inside the cone included, where the former analytic beam, which took its penumbra where the ray passes closest to the axis, went dark; its dust streaks are noise sampled along the beam, radiating from the light. The light is added to a picture Cesium has already tone mapped, so the output goes through a filmic roll-off (ACES) rather than clipping to flat white.

`SnowLine` and `ValleyFog` compute each pixel's height relative to the camera, in double precision on the CPU for the camera, so they stay accurate far from the origin. The snow's slope comes from the normal rebuilt from the neighboring pixels. The sky and the ground too low for any snow leave the pass before the normal and the noise, most of its cost. The fog's light is the light it scatters toward the eye: by day, its color tinted by Cesium's clear sky toward the view, warm toward the sun and blue away from it, read from the table of 65 colors `Precipitation`'s haze reads, seen from the fog's top, and the sun's light scattered forward by its droplets, in its hue through the air as it lights the clouds, warm and dimmer near the horizon, a Henyey-Greenstein lobe of asymmetry 0.8, so the fog glows looking toward a low sun and not away from it; with `Clouds` in the scene, the sun's share comes through their shadow map, read a mean free path into the fog, where most of its light comes from, so the fog under a deck has no glow and the gaps light it. A moonlit blue at night, as bright as `scene.fog.minimumBrightness`, as Cesium's own fog. `lighting` 0 keeps the color, flat. On an Intel UHD 630 at 1201 x 647 the lighting adds nothing measurable to the frame. Its density keeps a ramp under the top, `softness` high, rather than a peak below it: a valley fog fills the valley to its floor. Both work in 3D only. `SnowLine`'s `patchiness` turns the coverage from the snow's opacity into the share of the ground it covers: the same noise that breaks up the edge of the snow line thins it into patches. Its `sunDirection` is for a scene lit by a light of its own, where Cesium's sun would shade the snow the wrong way: `scene.light.direction` is the way a light travels, so give its negation.

`SnowLine`, `ValleyFog`, `Precipitation`, `RainRings`, `Clouds`, `Lightning`, `Toy`, `WhiteModel`, `Dufour`, `TiltShift`, `Spotlight` and `MotionBlur` read the depth buffer. The post-process stages only get the terrain's depth when it is depth tested, so `globe.depthTestAgainstTerrain` is on while any of them is active and restored when the last one is deactivated: billboards and labels that show through the terrain can be hidden by it meanwhile. `acquireTerrainDepth(scene)` and `releaseTerrainDepth(scene)` share that setting with anything else that needs the terrain's depth: the first acquire turns it on, the last release puts back what the scene had. A stage that reads the depth uses `acquireDepthTexture(scene)` and `releaseDepthTexture(scene)` instead, as the effects do: Cesium clears the depth only in a frame with something to draw, so a view of the sky alone would get an earlier view's depth, its terrain under the haze; with them, the terrain's depth is tested and an invisible box in `scene.primitives` stays ahead of the camera. `@geoblocks/cesium-binoculars`' lens uses these, `@geoblocks/cesium-path-flyover`'s trail the first ones.

The depth they read is the nearest of Cesium's frustums': with `scene.logarithmicDepthBuffer` off, Cesium splits the view into frustums of `farToNearRatio` (1000 by default) from the near plane, and only the nearest one's depth reaches the stages. What lies past the split has no depth there: `Toy` and `WhiteModel` paint their sky over it and draw no edge on it, `TiltShift` blurs it as the far background, `SnowLine` and `ValleyFog` take it for sky. Keep the logarithmic depth buffer on, or set `camera.frustum.near` so that one frustum holds the scene (a near plane of 0.3 m reaches 300 m).

Each effect is a full-screen pass, about 1 to 5 ms per frame at full HD on an integrated GPU, on top of a scene that may already be near its budget: Chrome then stalls for hundreds of milliseconds at a time rather than slowing down evenly. If activating an effect brings that on, the cheapest lever is `scene.msaaSamples = 1` while it is active, restored when it is deactivated, as `@geoblocks/cesium-flyto` does for its flights: 4x multisampling costs more than the effect itself, and a moving picture hides the aliasing.
