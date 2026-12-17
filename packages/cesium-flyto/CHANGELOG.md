# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## [0.3.4](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.3.3...%40geoblocks%2Fcesium-flyto%400.3.4) (2026-12-17)

### Bug Fixes

* peer on any 0.x of cesium-post-process from the one each uses ([b1e29a2](https://github.com/geoblocks/cesium-helpers/commit/b1e29a2f695c85030e40b3531e394eecae081013))


## [0.3.3](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.3.2...%40geoblocks%2Fcesium-flyto%400.3.3) (2026-11-25)

### Bug Fixes

* peer on cesium-post-process 0.8, 0.9 or 0.10 ([39545f2](https://github.com/geoblocks/cesium-helpers/commit/39545f2fc2d9e2c4661efd2c06b0b79ce2b9e04f))


## [0.3.2](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.3.1...%40geoblocks%2Fcesium-flyto%400.3.2) (2026-11-10)

### Bug Fixes

* peer on cesium-post-process 0.8 or 0.9 ([a3e04da](https://github.com/geoblocks/cesium-helpers/commit/a3e04da2ba204e86f78784c5c0b33b2d364f73e0))


## [0.3.1](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.3.0...%40geoblocks%2Fcesium-flyto%400.3.1) (2026-11-09)

### Bug Fixes

* **cesium-flyto:** peer on cesium-post-process ([f4c32f6](https://github.com/geoblocks/cesium-helpers/commit/f4c32f6d15ff92792dd1e29d20b3da53b86503b0))


# [0.3.0](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.2.3...%40geoblocks%2Fcesium-flyto%400.3.0) (2026-11-06)

* refactor(cesium-flyto)!: keep the state in private fields ([251d914](https://github.com/geoblocks/cesium-helpers/commit/251d9145b0a6b0fd7fb3d58182290d439263c2a7))

### BREAKING CHANGES

* the classes' name_ members, private by convention, are
  private elements: code that read them gets undefined, code that set them
  changes nothing.


## [0.2.3](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.2.2...%40geoblocks%2Fcesium-flyto%400.2.3) (2026-11-03)

### Bug Fixes

* import eastNorthUpToFixedFrame from @cesium/core ([e543083](https://github.com/geoblocks/cesium-helpers/commit/e543083ee05b504bd3fad3ee46c868b5c972fb11))


## [0.2.2](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.2.1...%40geoblocks%2Fcesium-flyto%400.2.2) (2026-11-02)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.2.1](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.2.0...%40geoblocks%2Fcesium-flyto%400.2.1) (2026-10-27)

**Note:** Version bump only for package @geoblocks/cesium-flyto





# [0.2.0](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.6...%40geoblocks%2Fcesium-flyto%400.2.0) (2026-10-26)

### Build System

* publish built JavaScript and type declarations from dist/ ([#185](https://github.com/geoblocks/cesium-helpers/issues/185)) ([327d71e](https://github.com/geoblocks/cesium-helpers/commit/327d71e5ccf4c1e86477f25d262816db785f419b))

### BREAKING CHANGES

* the published files moved from the package root to dist/, so deep imports such as @geoblocks/cesium-compass/cesium-compass.js no longer resolve, and the exports map only exposes the package entry point (cesium-obstacles also exposes ./triangle-mesh.js, ./triangle-trees.js, ./gltf-mesh.js and ./mesh-builder.js).


## [0.1.6](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.5...%40geoblocks%2Fcesium-flyto%400.1.6) (2026-10-25)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.1.5](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.4...%40geoblocks%2Fcesium-flyto%400.1.5) (2026-10-25)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.1.4](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.3...%40geoblocks%2Fcesium-flyto%400.1.4) (2026-10-23)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.1.3](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.2...%40geoblocks%2Fcesium-flyto%400.1.3) (2026-10-15)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.1.2](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.1...%40geoblocks%2Fcesium-flyto%400.1.2) (2026-10-15)

**Note:** Version bump only for package @geoblocks/cesium-flyto





## [0.1.1](https://github.com/geoblocks/cesium-helpers/compare/%40geoblocks%2Fcesium-flyto%400.1.0...%40geoblocks%2Fcesium-flyto%400.1.1) (2026-10-14)

**Note:** Version bump only for package @geoblocks/cesium-flyto





# 0.1.0 (2026-10-14)

### Bug Fixes

* read the shaders' textures in high precision ([afcf68d](https://github.com/geoblocks/cesium-helpers/commit/afcf68de6f1bfc7867bdec895d6bc24a44a7074e))

### Features

* add cesium-flyto, fly toward the double-clicked position ([f5c5419](https://github.com/geoblocks/cesium-helpers/commit/f5c5419575443cce67872a38ce18a2aec359978d))
* add cesium-path-flyover, a camera flyover along a GPX or GeoJSON track ([e0e9cd5](https://github.com/geoblocks/cesium-helpers/commit/e0e9cd5ede69fc2bb41034398f3cf57a55109cc8))
* flyto motion blur and depth of field during the flight ([a7ef060](https://github.com/geoblocks/cesium-helpers/commit/a7ef060c47e77b4629a65510308a936b70fda542))
