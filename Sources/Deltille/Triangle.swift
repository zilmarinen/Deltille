//
//  Triangle.swift
//  Deltille
//
//  Created by Zack Brown on 23/05/2024.
//

import Euclid
import Foundation

// MARK: Triangle

/// A pointy-topped or flat-topped triangle tile on a triangular lattice.
///
/// Triangles use cube-like integer coordinates. The orientation of a triangle is a per-tile
/// property, not a separate lattice:
///
/// - Pointy (pointing up): `x + y + z == 0`
/// - Flat (pointing down): `x + y + z == -1`
///
/// The origin `[0, 0, 0]` is the centre of a pointy triangle. Adjacent triangles always have
/// opposite orientation.
///
/// The dual tile type of a triangle is a ``Hexagon``: every hexagon can be subdivided into
/// six equilateral triangles.
///
/// ```swift
/// let triangle = Triangle(0, 0, -1)
///
/// triangle.isPointy // false
/// ```
public struct Triangle: Tile {
    
    /// The dual tile type of the triangle: a ``Hexagon``.
    public typealias D = Hexagon
    
    /// The `x` component of the triangle.
    public let x: Int
    
    /// The `y` component of the triangle.
    public let y: Int
    
    /// The `z` component of the triangle.
    public let z: Int
    
    /// Creates a triangle from its integer components.
    ///
    /// The components must satisfy the invariant `x + y + z == 0` for a pointy triangle or
    /// `x + y + z == -1` for a flat triangle.
    ///
    /// - Parameters:
    ///   - x: The `x` component.
    ///   - y: The `y` component.
    ///   - z: The `z` component.
    ///
    /// ```swift
    /// let triangle = Triangle(0, 1, -1)
    /// ```
    public init(_ x: Int,
                _ y: Int,
                _ z: Int) {
        
        self.x = x
        self.y = y
        self.z = z
    }
    
    /// Creates a triangle from a position in world space.
    ///
    /// The vector is interpreted on the `xz` plane of the lattice at the given lattice size
    /// and converted to the triangle that contains it.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    ///
    /// ```swift
    /// let triangle = Triangle(Vector(0.5, 0, 0.8), 1.0)
    /// ```
    public init(_ vector: Vector,
                _ lattice: Double = 1.0) {
        
        let i = ceil((vector.z - .sqrt3d3 * vector.x) / lattice)
        let j = floor((.sqrt3d3 * 2.0 * vector.x) / lattice) + 1
        let k = ceil((-vector.z - .sqrt3d3 * vector.x) / lattice)
        
        let triangle = Triangle(Int(round((i - k) / 3.0)),
                                Int(round((j - i) / 3.0)),
                                Int(round((k - j) / 3.0)))
        
        let triangles = [triangle] + triangle.adjacent
        
        let closest = triangles.first {
            
            $0.contains(vector,
                        .tile,
                        lattice)
        } ?? triangle
        
        self.init(closest.x,
                  closest.y,
                  closest.z)
    }
}

public extension Triangle {
    
    /// The size parameter of the triangle for a given scale.
    ///
    /// - Parameter scale: The scale to look up the size for.
    /// - Returns: `1` for ``Scale/tile``, `7` for ``Scale/chunk`` and `31` for ``Scale/region``.
    static func size(for scale: Scale) -> Int {
        
        switch scale {
            
        case .tile: 1
        case .chunk: 7
        case .region: 31
        }
    }
}

public extension Triangle {
    
    /// Whether the triangle is pointy (pointing up).
    ///
    /// A pointy triangle satisfies `x + y + z == 0`. A flat triangle satisfies
    /// `x + y + z == -1`.
    ///
    /// ```swift
    /// Triangle(0, 1, -1).isPointy // true
    /// Triangle(0, 0, -1).isPointy // false
    /// ```
    var isPointy: Bool {
        
        equalToZero
    }
    
    /// The orientation of the triangle in radians.
    ///
    /// A pointy triangle has an orientation of `0`, a flat triangle an orientation of `pi`.
    var orientation: Double {
        
        isPointy ? 0.0 : .pi
    }
}

public extension Triangle {
    
    /// Determines whether a world-space vector lies within the triangle.
    ///
    /// The vector is tested against the world-space polygon of the triangle at the given
    /// scale.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - scale: The scale at which to evaluate containment. Defaults to ``Scale/default``.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: `true` if the vector lies within the triangle.
    ///
    /// ```swift
    /// let triangle = Triangle.zero
    /// let inside = triangle.contains(Vector(0.2, 0, 0.4), .tile, 1.0)
    /// ```
    func contains(_ vector: Vector,
                  _ scale: Scale = .default,
                  _ lattice: Double = 1.0) -> Bool {
        
        let c0 = vertex(.c0,
                        scale).vector(lattice)
        let c1 = vertex(.c1,
                        scale).vector(lattice)
        let c2 = vertex(.c2,
                        scale).vector(lattice)
        
        let v0 = c2 - c0
        let v1 = c1 - c0
        let v2 = vector - c0
        
        let v0v0 = v0.dot(v0)
        let v0v1 = v0.dot(v1)
        let v0v2 = v0.dot(v2)
        let v1v1 = v1.dot(v1)
        let v1v2 = v1.dot(v2)
        
        let denominator = (v0v0 * v1v1 - v0v1 * v0v1)
        if abs(denominator) < 1e-8 { return false }
        
        let inverse = 1.0 / denominator
        let u = (v1v1 * v0v2 - v0v1 * v1v2) * inverse
        let v = (v0v0 * v1v2 - v0v1 * v0v2) * inverse
        
        return (u >= 0.0) && (v >= 0.0) && (u + v <= 1.0)
    }
    
    /// All triangles within a distance of the triangle.
    ///
    /// - Parameter radius: The radius of the disc in tiles.
    /// - Returns: A set of triangles within the given radius, including the triangle itself.
    ///
    /// ```swift
    /// let triangle = Triangle.zero
    /// let disc = triangle.disc(1)
    /// ```
    func disc(_ radius: Int) -> Set<Self> {
        
        var tiles: Set<Self> = []
        
        for i in -radius...radius {
            
            for j in -radius...radius {
                
                let s = -1 - (sum + i + j)
                
                for k in s...(s + 1) {
                    
                    if abs(i) + abs(j) + abs(k) <= radius {
                        
                        tiles.insert(self + .init(i, j, k))
                    }
                }
            }
        }
        
        return tiles
    }
    
    /// The neighbouring triangle across the given edge.
    ///
    /// The neighbouring triangle always has the opposite orientation.
    ///
    /// - Parameter edge: The edge of the triangle.
    /// - Returns: The triangle that shares the given edge.
    ///
    /// ```swift
    /// let triangle = Triangle.zero
    /// let neighbour = triangle.neighbour(.e0) // Triangle(-1, 0, 0)
    /// ```
    func neighbour(_ edge: Edge) -> Triangle {
        
        switch edge {
            
        case .e0:
            
            self + (isPointy ? -.unitX : .unitX)
            
        case .e1:
            
            self + (isPointy ? -.unitY : .unitY)
            
        case .e2:
            
            self + (isPointy ? -.unitZ : .unitZ)
        }
    }
    
    /// The lattice vertex at the given corner of the triangle.
    ///
    /// - Parameters:
    ///   - corner: The corner of the triangle.
    ///   - scale: The scale at which to evaluate the vertex. Defaults to ``Scale/default``.
    /// - Returns: The lattice vertex at the given corner.
    ///
    /// ```swift
    /// let triangle = Triangle.zero
    /// let vertex = triangle.vertex(.c0, .chunk)
    /// ```
    func vertex(_ corner: Corner,
                _ scale: Scale = .default) -> Vertex {
        
        let size = Self.size(for: scale)
        let u = (size / 3) + 1
        let v = u / 2
        
        let dx = Vertex(u, -v, -v)
        let dy = Vertex(-v, u, -v)
        let dz = Vertex(-v, -v, u)
        
        let origin = Vertex(dx.x * x + dy.x * y + dz.x * z,
                            dx.y * x + dy.y * y + dz.y * z,
                            dx.z * x + dy.z * y + dz.z * z)
        
        switch corner {
            
        case .c0:
            
            return origin + (isPointy ? dx : .one - dx)
            
        case .c1:
            
            return origin + (isPointy ? dy : .one - dy)
            
        case .c2:
            
            return origin + (isPointy ? dz : .one - dz)
        }
    }
}

// MARK: Corner

public extension Triangle {
    
    /// A corner of a triangle.
    ///
    /// A triangle has three corners, `c0` through `c2`.
    ///
    /// ```swift
    /// let corner = Triangle.Corner.c0
    ///
    /// corner.corners // [.c1, .c2]
    /// corner.edges // [.e0, .e2]
    /// ```
    enum Corner: Int, Deltille.Corner {
        
        case c0, c1, c2
        
        /// A stable string representation of the corner.
        public var id: String {
            
            "\(rawValue)"
        }
        
        /// The neighbouring corners adjacent to the corner.
        public var corners: [Corner] {
            
            switch self {
                
            case .c0: [.c1, .c2]
            case .c1: [.c2, .c0]
            case .c2: [.c0, .c1]
            }
        }
        
        /// The edges adjacent to the corner.
        public var edges: [Edge] {
            
            switch self {
                
            case .c0: [.e0, .e2]
            case .c1: [.e1, .e0]
            case .c2: [.e2, .e1]
            }
        }
    }
}

// MARK: Edge

public extension Triangle {
    
    /// An edge of a triangle.
    ///
    /// A triangle has three edges, `e0` through `e2`.
    ///
    /// ```swift
    /// let edge = Triangle.Edge.e0
    ///
    /// edge.corners // [.c2, .c1]
    /// edge.edges // [.e1, .e2]
    /// ```
    enum Edge: Int, Deltille.Edge {
        
        case e0, e1, e2
        
        /// A stable string representation of the edge.
        public var id: String {
            
            "\(rawValue)"
        }
        
        /// The corners that form the edge.
        public var corners: [Corner] {
            
            switch self {
                
            case .e0: [.c2, .c1]
            case .e1: [.c0, .c2]
            case .e2: [.c1, .c0]
            }
        }
        
        /// The neighbouring edges adjacent to the edge.
        public var edges: [Edge] {
            
            switch self {
                
            case .e0: [.e1, .e2]
            case .e1: [.e2, .e0]
            case .e2: [.e0, .e1]
            }
        }
    }
}

// MARK: Footprint

public extension Triangle {
    
    /// A collection of triangles anchored at an origin.
    ///
    /// The triangles passed to the initializer are interpreted as offsets from the origin and
    /// stored as absolute positions. For a flat origin, the offsets are negated before being
    /// applied. An offset of zero is ignored, so `tiles` never contains the origin.
    ///
    /// ```swift
    /// let origin = Triangle.zero
    /// let tiles: [Triangle] = [-.unitX, -.unitY, -.unitZ]
    ///
    /// let footprint = Triangle.Footprint(origin, tiles)
    ///
    /// let rotated = footprint.rotate(.clockwise)
    /// ```
    struct Footprint: Deltille.Footprint {
        
        /// The triangle that anchors the footprint.
        public let origin: Triangle
        
        /// The triangles that make up the footprint, excluding the origin.
        public let tiles: Set<Triangle>
        
        /// Creates a footprint from an origin and a list of triangle offsets.
        ///
        /// Offsets that map to the origin are ignored, so `tiles` never contains the origin.
        ///
        /// - Parameters:
        ///   - origin: The triangle that anchors the footprint.
        ///   - tiles: The offsets of the additional triangles, relative to the origin.
        public init(_ origin: Triangle,
                    _ tiles: [Triangle]) {
            
            self.origin = origin
            self.tiles = Set(tiles.compactMap {
                
                let tile = origin + (origin.isPointy ? $0 : -$0)
                
                return tile == origin ? nil : tile
            })
        }
        
        /// Rotates the footprint around its origin.
        ///
        /// Each triangle is rotated around the origin of the footprint, not the world origin.
        ///
        /// - Parameter rotation: The rotation to apply.
        /// - Returns: The rotated footprint.
        ///
        /// ```swift
        /// let rotated = footprint.rotate(.clockwise)
        /// ```
        public func rotate(_ rotation: Rotation) -> Self {
            
            let triangles = tiles.map {
                
                let relative = origin.isPointy ? ($0 - origin) : (origin - $0)
                
                return relative.rotate(rotation)
            }
            
            return .init(origin,
                         triangles)
        }
    }
}

// MARK: Rotation

public extension Triangle {
    
    /// A rotation of a triangle in turns of 120 degrees.
    ///
    /// A full rotation consists of three turns. Turn counts are wrapped into the range
    /// `0..<3`, so `Triangle.Rotation(-1)` is equivalent to `Triangle.Rotation(2)`.
    ///
    /// ```swift
    /// let rotation = Triangle.Rotation(1)
    ///
    /// rotation.turns // 1
    /// rotation.radians // 2 * pi / 3
    /// ```
    struct Rotation: Deltille.Rotation {
        
        /// The total number of turns in a full rotation: three.
        public static let turns: Int = 3
        
        /// The number of clockwise turns, wrapped into the range `0..<3`.
        public let turns: Int
        
        /// Creates a rotation from a turn count.
        ///
        /// - Parameter turns: The number of clockwise turns. The value is wrapped into the
        /// range `0..<3`.
        public init(_ turns: Int) {
            
            self.turns = Self.wrap(turns)
        }
    }
    
    /// Rotates the triangle around the world origin.
    ///
    /// Each turn applies a 120 degree clockwise rotation: `(x, y, z)` becomes `(y, z, x)`.
    ///
    /// - Parameter rotation: The rotation to apply.
    /// - Returns: The rotated triangle.
    ///
    /// ```swift
    /// let triangle = Triangle(0, 1, -1)
    /// let rotated = triangle.rotate(.clockwise)
    /// ```
    func rotate(_ rotation: Rotation) -> Self {
        
        var rotated = self
        
        for _ in 0..<rotation.turns {
            
            rotated = .init(rotated.y,
                            rotated.z,
                            rotated.x)
        }
        
        return rotated
    }
}

// MARK: Scale

public extension Triangle {
    
    /// The triangle transposed between two scales.
    ///
    /// Transposing a triangle between scales maps it to the corresponding triangle of the
    /// target scale that contains it. Transposing between the same scale returns the triangle
    /// unchanged.
    ///
    /// - Parameters:
    ///   - from: The scale of the triangle.
    ///   - to: The scale to transpose the triangle to.
    /// - Returns: The triangle at the target scale.
    ///
    /// ```swift
    /// let triangle = Triangle(4, 0, -4)
    /// let chunk = triangle.transpose(.tile, .chunk)
    /// ```
    func transpose(_ from: Scale,
                   _ to: Scale) -> Self {
        
        switch (from, to) {
            
        case (.tile, .chunk),
             (.chunk, .region):
            
            parent()
            
        case (.tile, .region):
            
            parent().parent()
            
        case (.chunk, .tile),
             (.region, .chunk):
            
            child()
            
        case (.region, .tile):
            
            child().child()
            
        default:
            
            self
        }
    }
    
    /// The child triangle of the triangle at a finer scale.
    ///
    /// The `size` parameter defines the scale of the subdivision: a parent of size `size`
    /// contains `size * size` child triangles.
    ///
    /// - Parameter size: The size of the subdivision. Defaults to `4`.
    /// - Returns: The child triangle at the finer scale.
    ///
    /// ```swift
    /// let tile = chunk.child()
    /// ```
    func child(_ size: Int = 4) -> Self {
        
        .init(x * size + (isPointy ? 0 : 1),
              y * size + (isPointy ? 0 : 1),
              z * size + (isPointy ? 0 : 1))
    }
    
    /// The parent triangle of the triangle at a coarser scale.
    ///
    /// The `size` parameter defines the scale of the subdivision: a parent of size `size`
    /// contains `size * size` child triangles.
    ///
    /// - Parameter size: The size of the subdivision. Defaults to `4`.
    /// - Returns: The parent triangle at the coarser scale.
    ///
    /// ```swift
    /// let chunk = triangle.parent()
    /// ```
    func parent(_ size: Int = 4) -> Self {
        
        .init(Int.floorDivision(x + 1, size),
              Int.floorDivision(y + 1, size),
              Int.floorDivision(z + 1, size))
    }
}

// MARK: Sieve

public extension Triangle {
    
    /// The tile and vertex set of a triangle at a given scale.
    ///
    /// A sieve describes the triangles and lattice vertices that make up the triangle at a
    /// coarser scale, in grid space:
    ///
    /// - ``Scale/tile`` — 1 triangle, 3 vertices
    /// - ``Scale/chunk`` — 16 triangles, 15 vertices
    /// - ``Scale/region`` — 256 triangles, 153 vertices
    ///
    /// ```swift
    /// let sieve = triangle.sieve(.chunk)
    ///
    /// let triangles = sieve.tiles
    /// let vertices = sieve.vertices
    /// ```
    struct Sieve: Deltille.Sieve {
        
        //
        //  v-------v-------v-------v-------v
        //    \ t / t \ t / t \ t / t \ t /
        //      v-------v-------v-------v
        //        \ t / t \ t / t \ t /
        //          v-------v-------v
        //            \ t / t \ t /
        //              v-------v
        //                \ t /
        //                  v
        //
        
        /// The triangle the sieve was generated from.
        public let origin: Triangle
        
        /// The scale of the sieve.
        public let scale: Scale
        
        /// The triangles that make up the sieve.
        public let tiles: Set<Triangle>
        
        /// The lattice vertices that make up the sieve.
        public let vertices: Set<Vertex>
        
        /// Creates a sieve from its components.
        ///
        /// - Parameters:
        ///   - origin: The triangle the sieve was generated from.
        ///   - scale: The scale of the sieve.
        ///   - tiles: The triangles that make up the sieve.
        ///   - vertices: The lattice vertices that make up the sieve.
        public init(_ origin: Triangle,
                    _ scale: Scale,
                    _ tiles: Set<Triangle>,
                    _ vertices: Set<Vertex>) {
            
            self.origin = origin
            self.scale = scale
            self.tiles = tiles
            self.vertices = vertices
        }
    }
    
    /// The sieve of the triangle at a given scale.
    ///
    /// - Parameter scale: The scale to sieve the triangle at.
    /// - Returns: The triangle and vertex set for the given scale.
    ///
    /// ```swift
    /// let sieve = triangle.sieve(.region)
    /// ```
    func sieve(_ scale: Scale) -> Sieve {
        
        var tiles: Set<Triangle> = []
        var vertices: Set<Vertex> = []
        
        let size = Self.size(for: scale)
        let columns = size / 2
        let offset = -(size / 3) / 2
        let pointy = isPointy
        
        let origin = transpose(scale,
                               .tile)
        
        for column in 0...columns {
            
            let rows = size - (column * 2)
            
            for row in 0..<rows {
                
                let x = offset + column
                let y = offset + (row / 2)
                let z = -x - y - (row % 2)
                
                let triangle = origin + Triangle(pointy ? x : -x,
                                                 pointy ? y : -z,
                                                 pointy ? z : -y)
                
                tiles.insert(triangle)
                
                guard triangle.isPointy == pointy else { continue }
                
                vertices.insert(.init(triangle.x + (pointy ? 0 : 1),
                                      triangle.y,
                                      triangle.z + 1))
                
                guard row == (rows - 1) else { continue }
                
                vertices.insert(.init(triangle.x + (pointy ? 0 : 1),
                                      triangle.y + 1,
                                      triangle.z))
                
                guard column == columns else { continue }
                
                vertices.insert(.init(triangle.x + (pointy ? 1 : 0),
                                      triangle.y + (pointy ? 0 : 1),
                                      triangle.z + (pointy ? 0 : 1)))
            }
        }
        
        return .init(self,
                     scale,
                     tiles,
                     vertices)
    }
}

// MARK: Stencil

public extension Triangle {
    
    /// A subdivided geometric representation of a triangle in world space.
    ///
    /// A triangle stencil subdivides the triangle into sixteen triangular divisions.
    ///
    /// ```swift
    /// let stencil = triangle.stencil(.tile)
    ///
    /// let perimeter = stencil.perimeter
    /// let vector = stencil.vertex(.center)
    /// let division = stencil.division(.d0)
    /// ```
    struct Stencil: Deltille.Stencil {
        
        //
        //  0-------3-------5-------8-------1
        //    \   /   \   /   \   /   \   /
        //      4-------6-------9-------12
        //        \   /   \ c /   \   /
        //          7------10-------13
        //            \   /   \   /
        //             11-------14
        //                \   /
        //                  2
        //
        
        /// A triangular division of the triangle.
        public enum Division: CaseIterable, Sendable {
            
            case d0, d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13, d14, d15
        }
        
        /// A vertex of the triangle stencil.
        public enum Vertex: CaseIterable, Sendable {
            
            case v0, v1, v2
            case v5, v7, v13
            case v6, v9, v10
            case v3, v4, v8, v11, v12, v14
            case center
        }
        
        /// The centre of the stencil in world space.
        public var center: Vector { (v0 + v1 + v2) / 3.0 }
        
        /// The perimeter of the stencil in world space.
        public var perimeter: [Vector] { [v0, v1, v2] }
        
        // Corners
        public let v0, v1, v2: Vector
        
        // Edge midpoints
        public let v5, v7, v13: Vector
        
        // Inner subdivision
        public let v6, v9, v10: Vector
        
        // Outer subdivisions
        public let v3, v4, v8, v11, v12, v14: Vector
        
        /// Creates a stencil from the three corner vertices of the triangle.
        ///
        /// The remaining vertices are derived from the corners: the edge midpoints, the
        /// inner subdivision and the outer subdivisions.
        ///
        /// - Parameters:
        ///   - v0: The world-space position of corner `c0`.
        ///   - v1: The world-space position of corner `c1`.
        ///   - v2: The world-space position of corner `c2`.
        public init(v0: Vector,
                    v1: Vector,
                    v2: Vector) {
            
            let v5 = v0.mid(v1)
            let v7 = v0.mid(v2)
            let v13 = v1.mid(v2)
            
            self.v0 = v0
            self.v1 = v1
            self.v2 = v2
            self.v5 = v5
            self.v7 = v7
            self.v13 = v13
            self.v6 = v5.mid(v7)
            self.v9 = v5.mid(v13)
            self.v10 = v7.mid(v13)
            self.v3 = v0.mid(v5)
            self.v4 = v0.mid(v7)
            self.v8 = v1.mid(v5)
            self.v11 = v2.mid(v7)
            self.v12 = v1.mid(v13)
            self.v14 = v2.mid(v13)
        }
        
        /// The vertices of a division of the stencil.
        ///
        /// Each division is one of the sixteen triangles that subdivide the stencil.
        ///
        /// - Parameter division: The division to look up.
        /// - Returns: The vertices that make up the division.
        ///
        /// ```swift
        /// let vertices = stencil.division(.d0) // [.v0, .v3, .v4]
        /// ```
        public func division(_ division: Division) -> [Vertex] {
            
            switch division {
                
            case .d0: [.v0, .v3, .v4]
            case .d1: [.v3, .v6, .v4]
            case .d2: [.v3, .v5, .v6]
            case .d3: [.v5, .v9, .v6]
            case .d4: [.v5, .v8, .v9]
            case .d5: [.v8, .v12, .v9]
            case .d6: [.v8, .v1, .v12]
            case .d7: [.v4, .v6, .v7]
            case .d8: [.v6, .v10, .v7]
            case .d9: [.v6, .v9, .v10]
            case .d10: [.v9, .v13, .v10]
            case .d11: [.v9, .v12, .v13]
            case .d12: [.v7, .v10, .v11]
            case .d13: [.v10, .v14, .v11]
            case .d14: [.v10, .v13, .v14]
            case .d15: [.v11, .v14, .v2]
            }
        }
        
        /// The world-space position of a stencil vertex.
        ///
        /// - Parameter vertex: The stencil vertex to look up.
        /// - Returns: The position of the vertex in world space.
        ///
        /// ```swift
        /// let vector = stencil.vertex(.center)
        /// ```
        public func vertex(_ vertex: Vertex) -> Vector {
            
            switch vertex {
                
            case .v0: v0
            case .v1: v1
            case .v2: v2
            case .v3: v3
            case .v4: v4
            case .v5: v5
            case .v6: v6
            case .v7: v7
            case .v8: v8
            case .v9: v9
            case .v10: v10
            case .v11: v11
            case .v12: v12
            case .v13: v13
            case .v14: v14
            case .center: center
            }
        }
    }
    
    /// The stencil of the triangle at a given scale.
    ///
    /// - Parameters:
    ///   - scale: The scale to stencil the triangle at.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: The subdivided geometric representation of the triangle at the given lattice size.
    ///
    /// ```swift
    /// let stencil = triangle.stencil(.chunk, 1.0)
    /// ```
    func stencil(_ scale: Scale,
                 _ lattice: Double = 1.0) -> Stencil {
        
        let v0 = Vector(vertex(.c0,
                               scale),
                        lattice)
        let v1 = Vector(vertex(.c1,
                               scale),
                        lattice)
        let v2 = Vector(vertex(.c2,
                               scale),
                        lattice)
        
        return .init(v0: v0,
                     v1: v1,
                     v2: v2)
    }
}

// MARK: Vertex

public extension Triangle {
    
    /// A vertex on a triangular lattice.
    ///
    /// Triangle vertices use the same integer coordinate space as triangles. The invariant of
    /// a vertex is `x + y + z == 1`.
    ///
    /// ```swift
    /// let vertex = Triangle.Vertex(1, 0, 0)
    ///
    /// let triangles = vertex.tiles // 6 triangles
    /// let vertices = vertex.vertices // 6 vertices
    /// let vector = vertex.vector(1.0)
    /// ```
    struct Vertex: Deltille.Vertex {
        
        /// The `x` component of the vertex.
        public let x: Int
        
        /// The `y` component of the vertex.
        public let y: Int
        
        /// The `z` component of the vertex.
        public let z: Int
        
        /// Creates a vertex from its integer components.
        ///
        /// - Parameters:
        ///   - x: The `x` component.
        ///   - y: The `y` component.
        ///   - z: The `z` component.
        public init(_ x: Int,
                    _ y: Int,
                    _ z: Int) {
            
            self.x = x
            self.y = y
            self.z = z
        }
        
        /// The triangles adjacent to the vertex.
        ///
        /// - Returns: The six triangles that share the vertex.
        public var tiles: [Triangle] {
            
            [.init(x, y, z) - (.unitX + .unitZ),
             .init(x, y, z) - .unitX,
             .init(x, y, z) - (.unitX + .unitY),
             .init(x, y, z) - .unitY,
             .init(x, y, z) - (.unitY + .unitZ),
             .init(x, y, z) - .unitZ]
        }
        
        /// The lattice vertices adjacent to the vertex.
        ///
        /// - Returns: The six lattice vertices adjacent to the vertex.
        public var vertices: [Self] {
            
            [self + (.unitX - .unitY),
             self + (.unitX - .unitZ),
             self + (.unitY - .unitZ),
             self + (.unitY - .unitX),
             self + (.unitZ - .unitX),
             self + (.unitZ - .unitY)]
        }
        
        /// The position of the vertex in world space.
        ///
        /// - Parameter lattice: The size of a single tile in world space. Defaults to `1.0`.
        /// - Returns: The position of the vertex on the `xz` plane.
        ///
        /// ```swift
        /// let vector = vertex.vector(1.0)
        /// ```
        public func vector(_ lattice: Double = 1.0) -> Vector {
            
            .init(self,
                  lattice)
        }
    }
}
