# Footprints

A ``Footprint`` defines a collection of tiles anchored at an origin. Footprints are useful for describing the shape occupied by an object on the lattice, for example the footprint of a building or a mesh.

```swift
let tiles: [Triangle] = [-.unitX,
                         -.unitY,
                         -.unitZ]

let footprint = Triangle.Footprint(.zero, tiles)
```

The tiles passed to the initializer are interpreted as offsets from the origin and stored as absolute positions. For a ``Triangle``, the offsets are interpreted relative to the orientation of the origin. An offset of zero is ignored, so ``Footprint/tiles`` never contains the origin.

## Operations

- ``Footprint/footprint`` — every tile of the footprint, including the origin
- ``Footprint/perimeter(_:)`` — the tiles surrounding the footprint at a given size
- `Footprint.intersects(_ footprint: Self)` — whether the footprint intersects another footprint
- `Footprint.intersects(_ tile: T)` — whether the footprint contains a tile
- ``Footprint/vertices(_:)`` — the unique lattice vertices of the footprint
- ``Footprint/unique(_:_:)`` — the unique tiles of the footprint, origin included, transposed between scales
