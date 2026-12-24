# Coordinate System

Deltille describes every point in grid space with three integer components, `x`, `y` and `z`. Concrete types must satisfy an invariant on the sum of the components which keeps the coordinate space compact and the math deterministic.

## Invariants

| Type | Invariant |
|---|---|
| Hexagon centre | `x + y + z == 0` |
| Hexagon vertex | `x + y + z == 1` or `x + y + z == -1` |
| Triangle centre (pointy) | `x + y + z == 0` |
| Triangle centre (flat) | `x + y + z == -1` |
| Triangle vertex | `x + y + z == 1` |

Use ``Coordinate/equalToZero``, ``Coordinate/equalToOne`` and ``Coordinate/equalToNegativeOne`` to validate a coordinate against the invariant of the type it belongs to.

## Hexagonal Lattice

The hexagonal lattice is flat-topped. The origin `[0, 0, 0]` is the centre of a flat-topped hexagon, and the axial directions are:

- `x` points down-right
- `y` points up-right
- `z` points up

A 60 degree clockwise rotation maps `(x, y, z)` to `(-z, -x, -y)`, and a 60 degree counter-clockwise rotation maps `(x, y, z)` to `(-y, -z, -x)`.

## Triangular Lattice

The triangular lattice is pointy-topped. The origin `[0, 0, 0]` is the centre of a pointy triangle. There is a single ``Triangle`` type: the orientation is a per-tile property, not a separate lattice. Adjacent triangles always have opposite orientation.

A 120 degree clockwise rotation maps `(x, y, z)` to `(y, z, x)`, and a 120 degree counter-clockwise rotation maps `(x, y, z)` to `(z, x, y)`.

## World Space

Tiles and vertices are projected onto the `xz` plane of world space, with `y` set to zero. The `lattice` parameter scales the grid in world space to allow for fine or coarse grid resolutions. The default value is `1.0`.

A ``Hexagon/Vertex`` converts to a world-space vector with:

```
x_world = (x - 0.5 * y - 0.5 * z) * lattice
z_world = (sqrt(3) / 2 * y - sqrt(3) / 2 * z) * lattice
```

A ``Triangle/Vertex`` converts to a world-space vector with:

```
x_world = (sqrt(3) / 2 * y - sqrt(3) / 2 * z) * lattice
z_world = (x - 0.5 * y - 0.5 * z) * lattice
```

Hexagons and triangles swap the `x` and `z` axes to align with their respective orientations. Use ``Vector.init(_:Hexagon.Vertex,_)`` and ``Vector.init(_:Triangle.Vertex,_)`` to perform the conversion, or the convenience methods ``Hexagon/Vertex/vector(_:)`` and ``Triangle/Vertex/vector(_:)``.

To convert a world-space vector back to grid space, use the initializers ``Hexagon/init(_:_:)`` and ``Triangle/init(_:_:)``.
