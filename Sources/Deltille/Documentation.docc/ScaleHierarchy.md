# Scale Hierarchy

The scale hierarchy groups tiles into progressively larger collections to facilitate optimized grid chunk loading and caching at runtime. Given a 2D vector in world space, the appropriate tile, chunk or region can be found by converting to grid space for any given lattice size.

## Scales

``Scale`` defines three levels:

| Scale | Hexagon | Triangle |
|---|---|---|
| ``Scale/tile`` | 1 tile | 1 tile |
| ``Scale/chunk`` | 19 tiles | 16 tiles |
| ``Scale/region`` | 133 tiles (7 chunks) | 256 tiles (16 chunks) |

The size parameter of a scale, returned by ``Tile/size(for:)``, drives the geometric representation of a tile at that scale:

| Scale | ``Hexagon/size(for:)`` | ``Triangle/size(for:)`` |
|---|---|---|
| ``Scale/tile`` | 1 | 1 |
| ``Scale/chunk`` | 3 | 7 |
| ``Scale/region`` | 7 | 31 |

## Mapping Between Scales

Use ``Tile/child(_:)`` and ``Tile/parent(_:)`` to map a tile between adjacent scales, and ``Tile/transpose(_:_:)`` to map a tile between any two scales.

For a ``Hexagon``, a parent of size `size` contains `3 * size * size + 3 * size + 1` child hexagons. For a ``Triangle``, a parent of size `size` contains `size * size` child triangles.

```swift
let hexagon = Hexagon(2, -2, 0)

let chunk = hexagon.transpose(.tile, .chunk)
let tile = chunk.transpose(.chunk, .tile)
```

Collections of tiles can be transposed as a whole with `Collection.transpose(_:_:)` and `Collection.unique(_:_:)`.

## Sieves and Stencils

A ``Sieve`` describes the tiles and lattice vertices that make up a tile at a coarser scale, in grid space:

```swift
let sieve = triangle.sieve(.chunk)

let triangles = sieve.tiles // 16 triangles
let vertices = sieve.vertices // 15 vertices
```

A ``Stencil`` describes the same subdivision as a geometric representation in world space:

```swift
let stencil = triangle.stencil(.tile)

let perimeter = stencil.perimeter
let center = stencil.vertex(.center)
```
