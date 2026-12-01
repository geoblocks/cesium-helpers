// The GPU's time for a scene's renders, by WebGL's timer queries (EXT_disjoint_timer_query_webgl2):
// Cesium counts frames per second (FrameRateMonitor, scene.debugShowFramesPerSecond), which the
// display's rate caps and the CPU's work is part of, and has no time of the GPU's.

/**
 * A value of sorted ones at a share of them, 0 to 1, with two decimals.
 * @param {number[]} sorted
 * @param {number} share
 */
const at = (sorted, share) => +sorted[Math.min(Math.floor(sorted.length * share), sorted.length - 1)].toFixed(2);

/**
 * The display's next frame.
 */
export const nextFrame = () => new Promise((resolve) => requestAnimationFrame(resolve));

/**
 * The name of the GPU that renders a scene, where the browser tells it.
 * @param {import('@cesium/engine').Scene} scene
 */
export function gpuName(scene) {
  const gl = scene.canvas.getContext('webgl2');
  const info = gl?.getExtension('WEBGL_debug_renderer_info');
  return info ? gl.getParameter(info.UNMASKED_RENDERER_WEBGL) : undefined;
}

/**
 * The GPU's time for renders of a scene, each requested, one per frame of the display, in
 * milliseconds: their median and their 90th percentile, of as many as were timed. Undefined where
 * the browser has no timer queries (nor WebGL 2), where the scene does not render, or where the
 * GPU's clock was disturbed meanwhile (a tab in the background, a change of power state), which
 * spoils them. One call at a time: a second one's queries would nest in the first's. Not timed:
 * what a preRender listener added before the call draws (the clouds' shadow map).
 * @param {import('@cesium/engine').Scene} scene
 * @param {number} [frames] the renders to time
 */
export async function gpuTime(scene, frames = 120) {
  const gl = scene.canvas.getContext('webgl2');
  const timer = gl?.getExtension('EXT_disjoint_timer_query_webgl2');
  if (!gl || !timer) {
    return undefined;
  }
  // clears the flag of an earlier disturbance
  gl.getParameter(timer.GPU_DISJOINT_EXT);
  /** @type {WebGLQuery[]} */
  const queries = [];
  const begin = () => {
    queries.push(/** @type {WebGLQuery} */ (gl.createQuery()));
    gl.beginQuery(timer.TIME_ELAPSED_EXT, queries.at(-1));
  };
  const end = () => gl.endQuery(timer.TIME_ELAPSED_EXT);
  scene.preRender.addEventListener(begin);
  scene.postRender.addEventListener(end);
  // not for ever, where the scene does not render
  for (let waited = 0; waited < 4 * frames && queries.length < frames; waited++) {
    scene.requestRender();
    await nextFrame();
  }
  scene.preRender.removeEventListener(begin);
  scene.postRender.removeEventListener(end);
  // a query's result comes a few frames after it ends
  for (let waited = 0; waited < 60 && queries.length > 0 && !gl.getQueryParameter(queries.at(-1), gl.QUERY_RESULT_AVAILABLE); waited++) {
    await nextFrame();
  }
  const disjoint = gl.getParameter(timer.GPU_DISJOINT_EXT);
  const times = queries
    .values()
    .filter((query) => gl.getQueryParameter(query, gl.QUERY_RESULT_AVAILABLE))
    .map((query) => gl.getQueryParameter(query, gl.QUERY_RESULT) / 1e6)
    .toArray()
    .sort((a, b) => a - b);
  queries.forEach((query) => gl.deleteQuery(query));
  return disjoint || times.length === 0 ? undefined : {frames: times.length, median: at(times, 0.5), p90: at(times, 0.9)};
}
