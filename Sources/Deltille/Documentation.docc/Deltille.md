# ``Deltille``

A Swift library for working with hexagonal and triangular grid systems.

## Overview

Deltille provides a mathematically rigorous grid coordinate system for non-rectangular lattices. It defines a system of flat-topped hexagons and pointy-topped triangles using the invariant `x + y + z == 0`, with translation, rotation and scaling baked into a small set of composable types.

Deltille is implementation-agnostic. It can be used within SpriteKit, SceneKit or any other 2D/3D rendering framework to define hierarchical data types, geometric structures and more:

- Generate procedural geometry constrained to a grid, for example by winding the unique outer vertices of a collection of neighbouring tiles.
- Subdivide a single tile into smaller tiles with a stencil or sieve to create tessellating patterns.
- Group tiles into chunks and regions to optimize grid loading and caching, and resolve a world-space vector to the appropriate tile, chunk or region.
- Traverse a collection of tiles to profile spatial data, such as the Manhattan distance for path finding.

## Helpers

Deltille adds a few convenience helpers to the `Vector` and `Double` types:

- `Vector.mid(_:)` — the midpoint between two vectors
- `Vector.init(_:Hexagon.Vertex,_)` and `Vector.init(_:Triangle.Vertex,_)` — convert a lattice vertex to a world-space vector
- `Double.sqrt3` — the square root of three
- `Double.sqrt3d2` — half of the square root of three
- `Double.sqrt3d3` — a third of the square root of three
- `Double.tau` — two pi

## Topics

### Tile Types

- ``Hexagon``
- ``Triangle``

### Protocols

- ``Tile``
- ``Coordinate``
- ``Vertex``
- ``Corner``
- ``Edge``
- ``Rotation``
- ``Rotatable``
- ``Footprint``
- ``Sieve``
- ``Stencil``

### Scale

- ``Scale``

### Concepts

- [Coordinate System](<doc:CoordinateSystem>)
- [Scale Hierarchy](<doc:ScaleHierarchy>)
- [Rotating](<doc:Rotating>)
- [Footprints](<doc:Footprints>)
