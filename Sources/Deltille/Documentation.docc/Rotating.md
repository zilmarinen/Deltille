# Rotating

A ``Rotation`` encodes a sequence of fixed-step turns around the world origin. Turn counts are wrapped to a non-negative value, so negative and out-of-range values are normalised.

The number of turns in a full rotation depends on the tile type:

| Type | Turns | Angle per turn |
|---|---|---|
| ``Hexagon`` | 6 | 60 degrees |
| ``Triangle`` | 3 | 120 degrees |

```swift
let rotation = Hexagon.Rotation(1)

rotation.turns // 1
rotation.radians // pi / 3
```

Use the static helpers ``Rotation/identity``, ``Rotation/clockwise`` and ``Rotation/counterClockwise`` for common rotations.

## Rotating Tiles

A ``Tile`` is rotated around the world origin. Each turn of a ``Hexagon`` maps `(x, y, z)` to `(-z, -x, -y)`, and each turn of a ``Triangle`` maps `(x, y, z)` to `(y, z, x)`.

```swift
let hexagon = Hexagon(1, 0, -1)

let rotated = hexagon.rotate(.clockwise)
```

## Rotating Footprints

A ``Footprint`` is rotated around its own origin, not the world origin. Each tile is converted to an offset from the origin, rotated, and converted back to an absolute position.

```swift
let tiles: [Triangle] = [-.unitX, -.unitY, -.unitZ]

let footprint = Triangle.Footprint(.zero, tiles)

let rotated = footprint.rotate(.init(-1))
```
