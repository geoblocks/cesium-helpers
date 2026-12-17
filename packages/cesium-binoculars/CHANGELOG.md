# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## [0.3.4](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.3.3...%40geoblocks%2Fcesium-binoculars%400.3.4) (2026-12-17)

### Bug Fixes

* peer on any 0.x of cesium-post-process from the one each uses ([b1e29a2](https://github.com/geoblocks/cesium-helpers/commit/b1e29a2f695c85030e40b3531e394eecae081013))


## [0.3.3](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.3.2...%40geoblocks%2Fcesium-binoculars%400.3.3) (2026-11-25)

### Bug Fixes

* peer on cesium-post-process 0.8, 0.9 or 0.10 ([39545f2](https://github.com/geoblocks/cesium-helpers/commit/39545f2fc2d9e2c4661efd2c06b0b79ce2b9e04f))


## [0.3.2](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.3.1...%40geoblocks%2Fcesium-binoculars%400.3.2) (2026-11-18)

### Bug Fixes

* **cesium-post-process:** clear the depth in a view of the sky alone ([b6cecb8](https://github.com/geoblocks/cesium-helpers/commit/b6cecb8939fe0e49de7eb7409e3b6e67e1bbf7ce))


## [0.3.1](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.3.0...%40geoblocks%2Fcesium-binoculars%400.3.1) (2026-11-10)

### Bug Fixes

* peer on cesium-post-process 0.8 or 0.9 ([a3e04da](https://github.com/geoblocks/cesium-helpers/commit/a3e04da2ba204e86f78784c5c0b33b2d364f73e0))


# [0.3.0](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.2.0...%40geoblocks%2Fcesium-binoculars%400.3.0) (2026-11-06)

* refactor(cesium-binoculars)!: keep the state in private fields ([099447a](https://github.com/geoblocks/cesium-helpers/commit/099447a0ebdb6f123b9697d5bf30dceec4497e31))

### Bug Fixes

* peer on cesium-post-process 0.8, which exports the terrain depth helpers ([8b43da6](https://github.com/geoblocks/cesium-helpers/commit/8b43da6f3b976346eb49b3b88d1a209ec3cb049a))

### Features

* share the terrain's depth testing between packages ([098f77c](https://github.com/geoblocks/cesium-helpers/commit/098f77c662cf14c168d3c868cb6062975ec0449a))

### BREAKING CHANGES

* the classes' name_ members, private by convention, are
  private elements: code that read them gets undefined, code that set them
  changes nothing.


# [0.2.0](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.1.0...%40geoblocks%2Fcesium-binoculars%400.2.0) (2026-10-26)

### Build System

* publish built JavaScript and type declarations from dist/ ([#185](https://github.com/geoblocks/cesium-helpers/issues/185)) ([327d71e](https://github.com/geoblocks/cesium-helpers/commit/327d71e5ccf4c1e86477f25d262816db785f419b))

### BREAKING CHANGES

* the published files moved from the package root to dist/, so deep imports such as @geoblocks/cesium-compass/cesium-compass.js no longer resolve, and the exports map only exposes the package entry point (cesium-obstacles also exposes ./triangle-mesh.js, ./triangle-trees.js, ./gltf-mesh.js and ./mesh-builder.js).


# [0.1.0](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-binoculars%400.0.2...%40geoblocks%2Fcesium-binoculars%400.1.0) (2026-10-14)

### Bug Fixes

* read the shaders' textures in high precision ([afcf68d](https://github.com/geoblocks/cesium-helpers/commit/afcf68de6f1bfc7867bdec895d6bc24a44a7074e))

### Features

* binoculars depth of field, rim vignetting, magnified lens flaws ([d625ba2](https://github.com/geoblocks/cesium-helpers/commit/d625ba2f4810d04cf2fa3991db409601b86122ca))
* binoculars eyepieces modeled on Red Dead Redemption 2 ([03ecef3](https://github.com/geoblocks/cesium-helpers/commit/03ecef37df36bb6b638e738f913ef2e045c3e793))
* binoculars look around in place, with an eyepiece mask and lens effects ([a42818d](https://github.com/geoblocks/cesium-helpers/commit/a42818d7a04e4731cc07ad3b6837acefbb6167b1))
* binoculars rangefinder reticle and distance ([17a4365](https://github.com/geoblocks/cesium-helpers/commit/17a436568785fbe2f8bb1726bfb018b64ffff711))
