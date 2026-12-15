[![Platforms](https://img.shields.io/badge/platforms-iOS%20|%20Mac-lightgray.svg)]()
[![Swift 6.2](https://img.shields.io/badge/swift-6.2-red.svg?style=flat)](https://developer.apple.com/swift)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-red?style=flat)](https://www.swift.org/documentation/package-manager/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](https://opensource.org/licenses/MIT)

- [Introduction](#deltille)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Documentation](#documentation)
- [Examples](#examples)
- [Credits](#credits)
- [License](#license)

# Deltille

Deltille is a Swift library for working with hexagonal and triangular grid systems. It provides robust data structures and utilities to make grid-based development simple, accurate, and efficient.

Hexagonal and triangular grids are deeply related through duality:

- Every hexagonal grid can be subdivided into equilateral triangles forming a triangular grid.
- Conversely, the dual graph of a triangular grid is a hexagonal grid and vice versa.
- This makes them complementary representations of the same underlying space. You can often solve problems easily by switching between them.

By supporting both grid types in a unified API, Deltille lets you take advantage of this relationship, making it easier to build flexible systems for geometry, navigation, or procedural generation.

## Features

- **Hexagonal & Triangular Grids**
  - Unified support for both coordinate systems with consistent APIs
  - Models both grid space and dual grid representations

- **Coordinate Conversion**
  - Easily convert between 2D Cartesian coordinates and 3D hexagonal grid coordinates
  - Seamless bridging between triangle and hexagon grid spaces

- **Neighbour & Vertex Navigation**
  - Convenient methods for traversing edge neighbours and corner vertices
  - Determine Manhattan distance between tiles in grid space

- **Scaling & Transformations**
  - Built-in support for scaling grid space and handling math such as subdivision and tessellation
  - Effortless rotation and intersection of triangle and hexagonal footprints

- **Composable API**
  - Designed to integrate cleanly into games, simulations, and visualization tools

- **Unit Tested**
  - Backed by a robust suite of unit tests covering all common use cases

## Installation

To install using Swift Package Manager, add this to the `dependencies:` section in your `Package.swift` file:

```swift
.package(url: "https://github.com/zilmarinen/Deltille.git", branch: "main")
```

### Requirements

- Swift 6.2+
- macOS 15+ / iOS 17+

### Dependencies

- [Euclid](https://github.com/nicklockwood/Euclid) — a Swift library for 3D geometry and mesh generation
- [Swift Collections](https://github.com/apple/swift-collections/tree/main) — an open-source package of data structure implementations

## Usage

Deltille defines a `Tile` archetype to which both `Triangle` and `Hexagon` conform, providing high-level utility methods for grid-based operations. Each `Tile` type defines a `Vertex` array representing positions in grid space.

### Triangles & Hexagons

Both `Triangle` and `Hexagon` `Tile` types can be used to model vertex positions along the `xz` plane of a triangular/hexagonal lattice.

```swift
let triangle = Triangle.zero

let adjacent = Triangle(0, 1, -1)
```

```swift
let hexagon = Hexagon.zero

let adjacent = Hexagon(0, 1, -1)
```

### Vertices

Vertices are the basic building blocks for defining `Tile` types. Vertices define the perimeter of a tile and their relationships between neighbouring tiles and vertices.

```swift
let triangle = Triangle.zero

let tiles = triangle.adjacent

let vertex = triangle.vertex(.c0)

let vertices = vertex.vertices
```

A collection of vertices can be flattened into the unique tiles adjacent to every vertex:

```swift
let vertices = triangle.vertices(.tile)

let tiles = vertices.tiles
```

### Scales

Vertices can be translated to and from constrained grid sizes using the `Scale` types:

- `.tile` — A single tile
- `.chunk` — A collection of 7 hexagon tiles or 16 triangle tiles
- `.region` — A grouping of 7 hexagon chunks or 16 triangle chunks

```swift
let vertices = triangle.vertices(.tile)

let vertex = hexagon.vertex(.c0, .chunk)
```

### Stencils & Sieves

Both a `Stencil` or `Sieve` can be used to subdivide a triangle into individual sub-triangles mapped to a specific grid scale:

- `Stencil` defines a discrete set of subdivided triangles and their vertices in world space
- `Sieve` calculates a dynamic range of subdivided triangles and their vertices in grid space

```swift
let stencil = triangle.stencil(.tile)

let vertices = stencil.perimeter

let vector = stencil.vertex(.center)
```

```swift
let sieve = triangle.sieve(.chunk)

let triangles = sieve.tiles

let vertices = sieve.vertices
```

### Rotations

A `Tile` `Rotation` encodes a sequence of fixed-step turns around the world origin, wrapped to a non-negative value.

```swift
let rotated = triangle.rotate(.init(1))

let rotated = hexagon.rotate(.init(-1))
```

### Footprints

A `Footprint` defines a collection of tiles which can be intersected and rotated around a given origin.

```swift
let tiles: [Triangle] = [.zero,
                         -.unitX,
                         -.unitY,
                         -.unitZ]

let footprint = Triangle.Footprint(.zero, tiles)

let rotated = footprint.rotate(.init(-1))

let perimeter = rotated.perimeter(1)
```

## Documentation

The public API is documented with [DocC](https://www.swift.org/documentation/docc/). Doc comments on every public type and method include usage examples, input parameters and return types, and the `Sources/Deltille/Documentation.docc` catalog organizes the documentation into topics:

- **Coordinate System** — grid space invariants, lattice conventions and world-space conversions
- **Scale Hierarchy** — scales, scale transposition, sieves and stencils
- **Rotation** — turn-based rotation for tiles and footprints
- **Footprints** — collections of tiles anchored at an origin

To generate the documentation, add the [DocC plugin](https://github.com/apple/swift-docc-plugin) to your `Package.swift` and run `swift package generate-documentation`.

## Examples

- [Regolith](https://github.com/zilmarinen/Regolith/) — generates meshes for predefined tessellations using Ortho-Tiling
- [Verdure](https://github.com/zilmarinen/Verdure/) — implements additional mesh generation for stylised foliage canopies on a triangular grid

## Credits

The Deltille framework is primarily the work of [Zack Brown](https://github.com/zilmarinen).

Special thanks go to:

- [Amit Patel](https://www.redblobgames.com) for deep dives into hexagonal grids and coordinate systems
- [Boris the Brave](https://www.boristhebrave.com) for articles on grid systems, dual contouring, marching cubes, and ortho-tiling
- [Oskar Stalberg](https://twitter.com/oskarstalberg) for posts on procedural generation, wave function collapse, and dual grids

## License

This project is licensed under the MIT License — see the [LICENSE.md](LICENSE.md) file for details.
