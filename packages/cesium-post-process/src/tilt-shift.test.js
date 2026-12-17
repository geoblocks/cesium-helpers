import {test} from 'node:test';
import assert from 'node:assert/strict';
import TiltShift from './tilt-shift.js';

const fakeViewer = () => ({scene: {postProcessStages: {add: () => {}, remove: () => {}}, requestRender: () => {}, primitives: {add: (/** @type {any} */ p) => p, remove: () => true}, preRender: {addEventListener: () => {}, removeEventListener: () => {}}}});

test('the blur runs at half resolution, its sigma in the passes\' pixels: the blur keeps its spread on the screen', () => {
  const stage = new TiltShift(fakeViewer(), {blur: 3}).createStage_(undefined);
  const blur = stage.get(0);
  for (const pass of [blur.get(0), blur.get(1)]) {
    assert.equal(pass.textureScale, 0.5);
    assert.equal(pass.uniforms.sigma, 1.5);
  }
});

test('a blur set once active reaches the passes, halved', () => {
  const tiltShift = new TiltShift(fakeViewer());
  tiltShift.active = true;
  tiltShift.blur = 6;
  assert.equal(tiltShift.blur, 6);
  const blur = tiltShift.stage_.get(0);
  assert.equal(blur.get(0).uniforms.sigma, 3);
  assert.equal(blur.get(1).uniforms.sigma, 3);
});

test('a blur under a pixel is a pixel\'s, faded in; none at 0: the passes never get a sigma their weights do not sum to 1 at', () => {
  const tiltShift = new TiltShift(fakeViewer(), {blur: 0});
  tiltShift.active = true;
  const [blur, shader] = [tiltShift.stage_.get(0), tiltShift.stage_.get(1)];
  for (const [value, strength] of [[0, 0], [0.25, 0.25], [1, 1], [4, 1]]) {
    tiltShift.blur = value;
    assert.equal(blur.get(0).uniforms.sigma, Math.max(value, 1) / 2);
    assert.equal(blur.get(1).uniforms.sigma, Math.max(value, 1) / 2);
    assert.equal(shader.uniforms.strength(), strength);
  }
});
