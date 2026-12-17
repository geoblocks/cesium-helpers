import {test} from 'node:test';
import assert from 'node:assert/strict';
import {Cartesian2, Cartesian3, Color} from '@cesium/core';
import Toy from './toy.js';
import WhiteModel from './white-model.js';

const fakeViewer = () => {
  const calls = [];
  return {calls, scene: {requestRender: () => calls.push('render')}};
};

test('the white model shares the toy\'s edges, with its own grading and occlusion', () => {
  const white = new WhiteModel(fakeViewer()).createStage_(undefined);
  const toy = new Toy(fakeViewer()).createStage_(undefined);
  for (const stage of [white, toy]) {
    assert.ok(stage.fragmentShader.includes('float creaseOf(') && stage.fragmentShader.includes('float outlineAt('));
  }
  assert.ok(white.fragmentShader.includes('float occludedAt(') && !toy.fragmentShader.includes('float occludedAt('));
  assert.deepEqual(Object.keys(white.uniforms).sort(), [...Object.keys(toy.uniforms), 'matte', 'occlusion', 'poche', 'radius', 'values'].sort());
});

test('the white model\'s defaults: white, its values pressed, a pale tint; the toy\'s options taken', () => {
  const white = new WhiteModel(fakeViewer(), {bevel: 0.02, values: [0.4, 0.9]});
  const {uniforms} = white.createStage_(undefined);
  assert.equal(uniforms.saturation(), 0);
  assert.equal(uniforms.bevel(), 0.02);
  assert.ok(Cartesian2.equals(uniforms.values(), new Cartesian2(0.4, 0.9)));
  assert.equal(uniforms.occlusion(), 0.35);
});

test('changing the occlusion asks for a render', () => {
  const viewer = fakeViewer();
  const white = new WhiteModel(viewer);
  white.occlusion = 0.5;
  white.radius = 2;
  white.values = [0.6, 1];
  assert.deepEqual(viewer.calls, ['render', 'render', 'render']);
  assert.equal(white.createStage_(undefined).uniforms.radius(), 2);
});

test('the poché: the darkest colors kept black below a tenth by default, 0 to press them too', () => {
  const viewer = fakeViewer();
  const white = new WhiteModel(viewer);
  assert.equal(white.createStage_(undefined).uniforms.poche(), 0.1);
  white.poche = 0;
  assert.equal(white.createStage_(undefined).uniforms.poche(), 0);
  assert.deepEqual(viewer.calls, ['render']);
});

test('matte: the scene\'s values by default, the studio\'s lights\' on the surfaces\' normals when asked', () => {
  const viewer = fakeViewer();
  const white = new WhiteModel(viewer);
  const stage = white.createStage_(undefined);
  assert.equal(stage.uniforms.matte(), 0);
  assert.ok(stage.fragmentShader.includes('vec3 normalAt(') && stage.fragmentShader.includes('float studioAt('));
  white.matte = 1;
  assert.equal(white.createStage_(undefined).uniforms.matte(), 1);
  assert.deepEqual(viewer.calls, ['render']);
  assert.equal(new WhiteModel(viewer, {matte: 0.5}).matte, 0.5);
});

test('an option given as undefined takes the white model\'s default, not the toy\'s', () => {
  const {uniforms} = new WhiteModel(fakeViewer(), {saturation: undefined, light: undefined}).createStage_(undefined);
  assert.equal(uniforms.saturation(), 0);
  assert.equal(uniforms.light(), 0.08);
});

test('the jump, in pixels\' sizes, from a crease to an outline: 20 by default, given, changed', () => {
  const viewer = fakeViewer();
  assert.equal(new Toy(viewer).createStage_(undefined).uniforms.jump(), 20);
  const white = new WhiteModel(viewer, {jump: 6});
  assert.equal(white.createStage_(undefined).uniforms.jump(), 6);
  white.jump = 8;
  assert.equal(white.jump, 8);
  assert.equal(white.createStage_(undefined).uniforms.jump(), 8);
  assert.deepEqual(viewer.calls, ['render']);
});

test('the outline is the near side of a jump measured against the far side\'s surface extrapolated, anti-aliased', () => {
  const shader = new Toy(fakeViewer()).createStage_(undefined).fragmentShader;
  assert.match(shader, /float farSide\(/);
  // the nearer of the neighbour and the extrapolation: beside a thin thing, the extrapolation through it is no jump
  const far = shader.slice(shader.indexOf('float farSide('));
  assert.equal(far.slice(0, far.indexOf('\n}')).match(/min\(d1, /g)?.length, 2);
  const outline = shader.slice(shader.indexOf('float outlineAt('));
  assert.doesNotMatch(outline.slice(0, outline.indexOf('\n}')), /step\(jump/);
});

test('the crease is the bend where the depth is affine on the screen, signed, fading out at a jump as the outline fades in', () => {
  const stages = [new Toy(fakeViewer()), new WhiteModel(fakeViewer())].map(effect => effect.createStage_(undefined));
  const crease = stages[0].fragmentShader.slice(stages[0].fragmentShader.indexOf('float creaseOf('));
  const body = crease.slice(0, crease.indexOf('\n}'));
  // a perspective view's bend in the depth's reciprocal: a plane at any slope bends by nothing, a floor seen at a grazing angle is not lit
  assert.match(body, /czm_orthographicIn3D != 1\.0\) \{\s+vec4 ratio = c \/ \(n \+ c\);/);
  assert.match(body, /smoothstep\(0\.75 \* limit, 1\.25 \* limit, far\)/);
  // a pixel's jump, whatever the bevel: one counted in spans shades the face behind every silhouette
  assert.match(body, /float limit = jump \* pixel;/);
  // both looks take its sign: lit outward, shaded inward
  for (const stage of stages) {
    assert.match(stage.fragmentShader, /\(crease > 0\.0 \? light : shade\) \* crease/);
  }
});

test('the outline\'s ink: black by default, the color given, for the white model too', () => {
  for (const Look of [Toy, WhiteModel]) {
    const look = new Look(fakeViewer());
    const {uniforms} = look.createStage_(undefined);
    assert.ok(Cartesian3.equals(uniforms.ink(), Cartesian3.ZERO));
    look.ink = new Color(0.4, 0.3, 0.2);
    assert.ok(Cartesian3.equals(uniforms.ink(), new Cartesian3(0.4, 0.3, 0.2)));
  }
});
