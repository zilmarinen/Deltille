//
//  Hexagon.swift
//  Deltille
//
//  Created by Zack Brown on 05/06/2024.
//

import Euclid
import Foundation

// MARK: Hexagon

/// A flat-topped hexagon tile on a hexagonal lattice.
///
/// Hexagons use cube-like integer coordinates with the invariant `x + y + z == 0`. The origin
/// `[0, 0, 0]` is the centre of a flat-topped hexagon, the `x` axis points down-right, the
/// `y` axis points up-right and the `z` axis points up.
///
/// The dual tile type of a hexagon is a ``Triangle``: every hexagon can be subdivided into
/// six equilateral triangles.
///
/// ```swift
/// let hexagon = Hexagon(1, -1, 0)
///
/// let neighbours = hexagon.adjacent
/// let distance = hexagon.distance(.zero) // 1
/// ```
public struct Hexagon: Tile {
    
    /// The dual tile type of the hexagon: a ``Triangle``.
    public typealias D = Triangle
    
    /// The `x` component of the hexagon.
    public let x: Int
    
    /// The `y` component of the hexagon.
    public let y: Int
    
    /// The `z` component of the hexagon.
    public let z: Int
    
    /// Creates a hexagon from its integer components.
    ///
    /// The components must satisfy the invariant `x + y + z == 0`.
    ///
    /// - Parameters:
    ///   - x: The `x` component.
    ///   - y: The `y` component.
    ///   - z: The `z` component.
    ///
    /// ```swift
    /// let hexagon = Hexagon(1, -1, 0)
    /// ```
    public init(_ x: Int,
                _ y: Int,
                _ z: Int) {
        
        self.x = x
        self.y = y
        self.z = z
    }
    
    /// Creates a hexagon from a position in world space.
    ///
    /// The vector is interpreted on the `xz` plane of the lattice at the given lattice size
    /// and converted to the hexagon that contains it.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    ///
    /// ```swift
    /// let hexagon = Hexagon(Vector(1.5, 0, 0.8), 1.0)
    /// ```
    public init(_ vector: Vector,
                _ lattice: Double = 1.0) {
        
        let i = ceil((vector.x - .sqrt3d3 * vector.z) / lattice)
        let j = floor((.sqrt3d3 * 2.0 * vector.z) / lattice) + 1
        let k = ceil((-vector.x - .sqrt3d3 * vector.z) / lattice)
        
        self.init(Int(round((i - k) / 3.0)),
                  Int(round((j - i) / 3.0)),
                  Int(round((k - j) / 3.0)))
    }
}

public extension Hexagon {
    
    /// The size parameter of the hexagon for a given scale.
    ///
    /// - Parameter scale: The scale to look up the size for.
    /// - Returns: `1` for ``Scale/tile``, `3` for ``Scale/chunk`` and `7` for ``Scale/region``.
    static func size(for scale: Scale) -> Int {
        
        switch scale {
            
        case .tile: 1
        case .chunk: 3
        case .region: 7
        }
    }
}

public extension Hexagon {
    
    /// Determines whether a world-space vector lies within the hexagon.
    ///
    /// The vector is tested against the world-space polygon of the hexagon at the given
    /// scale.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - scale: The scale at which to evaluate containment. Defaults to ``Scale/default``.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: `true` if the vector lies within the hexagon.
    ///
    /// ```swift
    /// let hexagon = Hexagon.zero
    /// let inside = hexagon.contains(Vector(0.5, 0, 0.5), .tile, 1.0)
    /// ```
    func contains(_ vector: Vector,
                  _ scale: Scale = .default,
                  _ lattice: Double = 1.0) -> Bool {
        
        let vertices = vertices(scale).map {
            
            $0.vector(lattice)
        }
        
        var sign = 0.0
        
        for corner in corners {
            
            let c0 = vertices[corner.rawValue]
            let c1 = vertices[(corner.rawValue + 1) % vertices.count]
            
            let dx = c1.x - c0.x
            let dz = c1.z - c0.z
            
            let px = vector.x - c0.x
            let pz = vector.z - c0.z
            
            let cross = dx * pz - dz * px
            
            guard cross != 0.0 else { continue }
            
            guard sign == 0.0 || (sign < 0.0) == (cross < 0.0) else {
                
                return false
            }
            
            sign = cross
        }
        
        return true
    }
    
    /// All hexagons within a hexagonal distance of the hexagon.
    ///
    /// - Parameter radius: The radius of the disc in tiles.
    /// - Returns: A set of hexagons within the given radius, including the hexagon itself.
    ///
    /// ```swift
    /// let hexagon = Hexagon.zero
    /// let disc = hexagon.disc(2) // 19 hexagons
    /// ```
    func disc(_ radius: Int) -> Set<Self> {
        
        var tiles: Set<Self> = []
        
        for i in -radius...radius {
            
            let start = max(-radius, -i - radius)
            let end = min(radius, -i + radius) + 1
            
            for j in start..<end {
                
                tiles.insert(self + .init(i, j, -i - j))
            }
        }
        
        return tiles
    }
    
    /// The hexagonal distance between the hexagon and another.
    ///
    /// This is the Manhattan distance between the two hexagons divided by two, which is the
    /// number of edges that must be crossed to travel between them.
    ///
    /// - Parameter other: The hexagon to measure the distance to.
    /// - Returns: The hexagonal distance between the two hexagons.
    ///
    /// ```swift
    /// let distance = Hexagon(1, -1, 0).distance(.zero) // 1
    /// ```
    func distance(_ other: Self) -> Int {
        
        (abs(x - other.x) + abs(y - other.y) + abs(z - other.z)) / 2
    }
    
    /// The neighbouring hexagon across the given edge.
    ///
    /// - Parameter edge: The edge of the hexagon.
    /// - Returns: The hexagon that shares the given edge.
    ///
    /// ```swift
    /// let hexagon = Hexagon.zero
    /// let neighbour = hexagon.neighbour(.e0) // Hexagon(1, 0, -1)
    /// ```
    func neighbour(_ edge: Edge) -> Hexagon {
        
        switch edge {
            
        case .e0:
            
            self + .unitX - .unitZ
            
        case .e1:
            
            self + .unitY - .unitZ
            
        case .e2:
            
            self + .unitY - .unitX
            
        case .e3:
            
            self + .unitZ - .unitX
            
        case .e4:
            
            self + .unitZ - .unitY
            
        case .e5:
            
            self + .unitX - .unitY
        }
    }
    
    /// The lattice vertex at the given corner of the hexagon.
    ///
    /// - Parameters:
    ///   - corner: The corner of the hexagon.
    ///   - scale: The scale at which to evaluate the vertex. Defaults to ``Scale/default``.
    /// - Returns: The lattice vertex at the given corner.
    ///
    /// ```swift
    /// let hexagon = Hexagon.zero
    /// let vertex = hexagon.vertex(.c0, .chunk)
    /// ```
    func vertex(_ corner: Corner,
                _ scale: Scale = .default) -> Vertex {
        
        let u = Self.size(for: scale)
        let v = u - 1
        let t = scale == .tile ? 0 : (scale == .chunk ? 1 : -2)
        
        let dx = Vertex(u, t, -v)
        let dy = Vertex(-v, u, t)
        let dz = Vertex(t, -v, u)
        
        let origin = Vertex(dx.x * x + dy.x * y + dz.x * z,
                            dx.y * x + dy.y * y + dz.y * z,
                            dx.z * x + dy.z * y + dz.z * z)
        
        switch corner {
            
        case .c0:
            
            return origin + dx
            
        case .c1:
            
            return origin - dz
            
        case .c2:
            
            return origin + dy
            
        case .c3:
            
            return origin - dx
            
        case .c4:
            
            return origin + dz
            
        case .c5:
            
            return origin - dy
        }
    }
}

// MARK: Corner

public extension Hexagon {
    
    /// A corner of a hexagon.
    ///
    /// A hexagon has six corners, `c0` through `c5`.
    ///
    /// ```swift
    /// let corner = Hexagon.Corner.c0
    ///
    /// corner.corners // [.c1, .c5]
    /// corner.edges // [.e0, .e5]
    /// ```
    enum Corner: Int, Deltille.Corner {
        
        case c0, c1, c2, c3, c4, c5
        
        /// A stable string representation of the corner.
        public var id: String {
            
            "\(rawValue)"
        }
        
        /// The neighbouring corners adjacent to the corner.
        public var corners: [Corner] {
            
            switch self {
                
            case .c0: [.c1, .c5]
            case .c1: [.c2, .c0]
            case .c2: [.c3, .c1]
            case .c3: [.c4, .c2]
            case .c4: [.c5, .c3]
            case .c5: [.c0, .c4]
            }
        }
        
        /// The edges adjacent to the corner.
        public var edges: [Edge] {
            
            switch self {
                
            case .c0: [.e0, .e5]
            case .c1: [.e1, .e0]
            case .c2: [.e2, .e1]
            case .c3: [.e3, .e2]
            case .c4: [.e4, .e3]
            case .c5: [.e5, .e4]
            }
        }
    }
}

// MARK: Edge

public extension Hexagon {
    
    /// An edge of a hexagon.
    ///
    /// A hexagon has six edges, `e0` through `e5`.
    ///
    /// ```swift
    /// let edge = Hexagon.Edge.e0
    ///
    /// edge.corners // [.c1, .c0]
    /// edge.edges // [.e1, .e5]
    /// ```
    enum Edge: Int, Deltille.Edge {
        
        case e0, e1, e2, e3, e4, e5
        
        /// A stable string representation of the edge.
        public var id: String {
            
            "\(rawValue)"
        }
        
        /// The corners that form the edge.
        public var corners: [Corner] {
            
            switch self {
                
            case .e0: [.c1, .c0]
            case .e1: [.c2, .c1]
            case .e2: [.c3, .c2]
            case .e3: [.c4, .c3]
            case .e4: [.c5, .c4]
            case .e5: [.c0, .c5]
            }
        }
        
        /// The neighbouring edges adjacent to the edge.
        public var edges: [Edge] {
            
            switch self {
                
            case .e0: [.e1, .e5]
            case .e1: [.e2, .e0]
            case .e2: [.e3, .e1]
            case .e3: [.e4, .e2]
            case .e4: [.e5, .e3]
            case .e5: [.e0, .e4]
            }
        }
    }
}

// MARK: Footprint

public extension Hexagon {
    
    /// A collection of hexagons anchored at an origin.
    ///
    /// The hexagons passed to the initializer are interpreted as offsets from the origin and
    /// stored as absolute positions. An offset of zero is ignored, so `tiles` never contains
    /// the origin.
    ///
    /// ```swift
    /// let origin = Hexagon.zero
    /// let tiles: [Hexagon] = [.unitX, .unitY]
    ///
    /// let footprint = Hexagon.Footprint(origin, tiles)
    ///
    /// let rotated = footprint.rotate(.clockwise)
    /// ```
    struct Footprint: Deltille.Footprint {
        
        /// The hexagon that anchors the footprint.
        public let origin: Hexagon
        
        /// The hexagons that make up the footprint, excluding the origin.
        public let tiles: Set<Hexagon>
        
        /// Creates a footprint from an origin and a list of hexagon offsets.
        ///
        /// Offsets that map to the origin are ignored, so `tiles` never contains the origin.
        ///
        /// - Parameters:
        ///   - origin: The hexagon that anchors the footprint.
        ///   - tiles: The offsets of the additional hexagons, relative to the origin.
        public init(_ origin: Hexagon,
                    _ tiles: [Hexagon]) {
            
            self.origin = origin
            self.tiles = Set(tiles.compactMap {
                
                let tile = $0 + origin
                
                return tile == origin ? nil : tile
            })
        }
        
        /// Rotates the footprint around its origin.
        ///
        /// Each hexagon is rotated around the origin of the footprint, not the world origin.
        ///
        /// - Parameter rotation: The rotation to apply.
        /// - Returns: The rotated footprint.
        ///
        /// ```swift
        /// let rotated = footprint.rotate(.clockwise)
        /// ```
        public func rotate(_ rotation: Rotation) -> Self {
            
            let hexagons = tiles.map {
                
                let relative = $0 - origin
                
                return relative.rotate(rotation)
            }
            
            return .init(origin,
                         hexagons)
        }
    }
}

// MARK: Rotation

public extension Hexagon {
    
    /// A rotation of a hexagon in turns of 60 degrees.
    ///
    /// A full rotation consists of six turns. Turn counts are wrapped into the range `0..<6`,
    /// so `Hexagon.Rotation(-1)` is equivalent to `Hexagon.Rotation(5)`.
    ///
    /// ```swift
    /// let rotation = Hexagon.Rotation(1)
    ///
    /// rotation.turns // 1
    /// rotation.radians // pi / 3
    /// ```
    struct Rotation: Deltille.Rotation {
        
        /// The total number of turns in a full rotation: six.
        public static let turns: Int = 6
        
        /// The number of clockwise turns, wrapped into the range `0..<6`.
        public let turns: Int
        
        /// Creates a rotation from a turn count.
        ///
        /// - Parameter turns: The number of clockwise turns. The value is wrapped into the
        /// range `0..<6`.
        public init(_ turns: Int) {
            
            self.turns = Self.wrap(turns)
        }
    }
    
    /// Rotates the hexagon around the world origin.
    ///
    /// Each turn applies a 60 degree clockwise rotation: `(x, y, z)` becomes
    /// `(-z, -x, -y)`.
    ///
    /// - Parameter rotation: The rotation to apply.
    /// - Returns: The rotated hexagon.
    ///
    /// ```swift
    /// let hexagon = Hexagon(1, 0, -1)
    /// let rotated = hexagon.rotate(.clockwise)
    /// ```
    func rotate(_ rotation: Rotation) -> Self {
        
        var rotated = self
        
        for _ in 0..<rotation.turns {
            
            rotated = .init(-rotated.z,
                            -rotated.x,
                            -rotated.y)
        }
        
        return rotated
    }
}

// MARK: Scale

public extension Hexagon {
    
    /// The hexagon transposed between two scales.
    ///
    /// Transposing a hexagon between scales maps it to the corresponding hexagon of the
    /// target scale that contains it. Transposing between the same scale returns the hexagon
    /// unchanged.
    ///
    /// - Parameters:
    ///   - from: The scale of the hexagon.
    ///   - to: The scale to transpose the hexagon to.
    /// - Returns: The hexagon at the target scale.
    ///
    /// ```swift
    /// let hexagon = Hexagon(2, -2, 0)
    /// let chunk = hexagon.transpose(.tile, .chunk)
    /// ```
    func transpose(_ from: Scale,
                   _ to: Scale) -> Self {
        
        switch (from, to) {
            
        case (.tile, .chunk):
            
            parent(2)
            
        case (.tile, .region):
            
            parent(2).parent().rotate(.counterClockwise)
            
        case (.chunk, .tile):
            
            child(2)
            
        case (.chunk, .region):
            
            parent().rotate(.counterClockwise)
            
        case (.region, .tile):
            
            child(2).child().rotate(.clockwise)
            
        case (.region, .chunk):
            
            child().rotate(.clockwise)
            
        default:
            
            self
        }
    }
    
    /// The child hexagon of the hexagon at a finer scale.
    ///
    /// The `size` parameter defines the scale of the subdivision: a parent of size `size`
    /// contains `3 * size * size + 3 * size + 1` child hexagons.
    ///
    /// - Parameter size: The size of the subdivision. Defaults to `1`.
    /// - Returns: The child hexagon at the finer scale.
    ///
    /// ```swift
    /// let tile = chunk.child(2)
    /// ```
    func child(_ size: Int = 1) -> Self {
        
        let shift = 3 * size + 2
        
        let a = y - z
        let b = z - x
        let c = x - y
        
        return .init(Int(floor(Double(shift * c + b) / 3)),
                     Int(floor(Double(shift * a + c) / 3)),
                     Int(floor(Double(shift * b + a) / 3)))
    }
    
    /// The parent hexagon of the hexagon at a coarser scale.
    ///
    /// The `size` parameter defines the scale of the subdivision: a parent of size `size`
    /// contains `3 * size * size + 3 * size + 1` child hexagons.
    ///
    /// - Parameter size: The size of the subdivision. Defaults to `1`.
    /// - Returns: The parent hexagon at the coarser scale.
    ///
    /// ```swift
    /// let chunk = hexagon.parent(2)
    /// ```
    func parent(_ size: Int = 1) -> Self {
        
        let area = Double(3 * size * size + 3 * size + 1)
        let shift = 3 * size + 2
        
        let a = floor(Double(z + y * shift) / area)
        let b = floor(Double(x + z * shift) / area)
        let c = floor(Double(y + x * shift) / area)
        
        return .init(Int(floor((1 + c - b) / 3)),
                     Int(floor((1 + a - c) / 3)),
                     Int(floor((1 + b - a) / 3)))
    }
}

// MARK: Sieve

public extension Hexagon {
    
    /// The tile and vertex set of a hexagon at a given scale.
    ///
    /// A sieve describes the hexagons and lattice vertices that make up the hexagon at a
    /// coarser scale, in grid space:
    ///
    /// - ``Scale/tile`` — 1 hexagon, 6 vertices
    /// - ``Scale/chunk`` — 19 hexagons, 54 vertices
    /// - ``Scale/region`` — 133 hexagons, 312 vertices
    ///
    /// ```swift
    /// let sieve = hexagon.sieve(.chunk)
    ///
    /// let hexagons = sieve.tiles
    /// let vertices = sieve.vertices
    /// ```
    struct Sieve: Deltille.Sieve {
        
        //
        //                   v-------v
        //                 /           \
        //       v-------v       h       v-------v
        //     /           \           /           \
        //   v       h       v-------v       h       v
        //     \           /           \           /
        //       v-------v       h       v-------v
        //     /           \           /           \
        //   v       h       v-------v       h       v
        //     \           /           \           /
        //       v-------v       h       v-------v
        //                 \           /
        //                   v-------v
        //
        
        /// The hexagon the sieve was generated from.
        public let origin: Hexagon
        
        /// The scale of the sieve.
        public let scale: Scale
        
        /// The hexagons that make up the sieve.
        public let tiles: Set<Hexagon>
        
        /// The lattice vertices that make up the sieve.
        public let vertices: Set<Vertex>
        
        /// Creates a sieve from its components.
        ///
        /// - Parameters:
        ///   - origin: The hexagon the sieve was generated from.
        ///   - scale: The scale of the sieve.
        ///   - tiles: The hexagons that make up the sieve.
        ///   - vertices: The lattice vertices that make up the sieve.
        public init(_ origin: Hexagon,
                    _ scale: Scale,
                    _ tiles: Set<Hexagon>,
                    _ vertices: Set<Vertex>) {
            
            self.origin = origin
            self.scale = scale
            self.tiles = tiles
            self.vertices = vertices
        }
    }
    
    /// The sieve of the hexagon at a given scale.
    ///
    /// - Parameter scale: The scale to sieve the hexagon at.
    /// - Returns: The hexagon and vertex set for the given scale.
    ///
    /// ```swift
    /// let sieve = hexagon.sieve(.region)
    /// ```
    func sieve(_ scale: Scale) -> Sieve {
        
        func chunk(tile: Hexagon,
                   scale: Scale) -> (tiles: Set<Hexagon>,
                                     vertices: Set<Vertex>) {
            
            let disc = tile.disc(Self.size(for: scale) - 1)
            
            let vertices = Set(disc.flatMap {
                
                $0.vertices(.tile)
            })
            
            return (disc,
                    vertices)
        }
        
        switch scale {
            
        case .tile,
             .chunk:
            
            let tile = transpose(scale,
                                 .tile)
            
            let (tiles, vertices) = chunk(tile: tile,
                                          scale: scale)
            
            return .init(self,
                         scale,
                         tiles,
                         vertices)
            
        case .region:
            
            let tile = transpose(scale,
                                 .tile)
            
            let origin = tile.transpose(.tile,
                                        .chunk)
            
            let chunks = (origin.adjacent + [origin]).transpose(.chunk,
                                                                .tile)
            
            let (tiles, vertices) = chunks.reduce(into: (tiles: Set<Hexagon>(),
                                                         vertices: Set<Hexagon
                                                             .Vertex>())) { result, tile in
                
                let (tiles, vertices) = chunk(tile: tile,
                                              scale: .chunk)
                
                result.tiles.formUnion(tiles)
                result.vertices.formUnion(vertices)
            }
            
            return .init(self,
                         scale,
                         tiles,
                         vertices)
        }
    }
}

// MARK: Stencil

public extension Hexagon {
    
    /// A subdivided geometric representation of a hexagon in world space.
    ///
    /// A hexagon stencil subdivides the hexagon into twelve triangular divisions around a
    /// center vertex.
    ///
    /// ```swift
    /// let stencil = hexagon.stencil(.tile)
    ///
    /// let perimeter = stencil.perimeter
    /// let vector = stencil.vertex(.center)
    /// let division = stencil.division(.d0)
    /// ```
    struct Stencil: Deltille.Stencil {
        
        //
        //      0----6----1
        //     /  \  |  /  \
        //    11 ~ \ | /  ~ 7
        //   /   ~  \|/  ~   \
        //   5-------c-------2
        //   \   ~  /|\  ~   /
        //    10 ~ / | \  ~ 8
        //     \  /  |  \  /
        //      4----9----3
        //
        
        /// A triangular division of the hexagon.
        public enum Division: CaseIterable, Sendable {
            
            case d0, d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11
        }
        
        /// A vertex of the hexagon stencil.
        public enum Vertex: CaseIterable, Sendable {
            
            case v0, v1, v2, v3, v4, v5
            case v6, v7, v8, v9, v10, v11
            case center
        }
        
        /// The centre of the stencil in world space.
        public var center: Vector { (v0 + v1 + v2 + v3 + v4 + v5) / 6.0 }
        
        /// The perimeter of the stencil in world space.
        public var perimeter: [Vector] { [v0, v1, v2, v3, v4, v5] }
        
        // Corners
        public let v0, v1, v2, v3, v4, v5: Vector
        
        // Edges
        public let v6, v7, v8, v9, v10, v11: Vector
        
        /// Creates a stencil from the six corner vertices of the hexagon.
        ///
        /// - Parameters:
        ///   - v0: The world-space position of corner `c0`.
        ///   - v1: The world-space position of corner `c1`.
        ///   - v2: The world-space position of corner `c2`.
        ///   - v3: The world-space position of corner `c3`.
        ///   - v4: The world-space position of corner `c4`.
        ///   - v5: The world-space position of corner `c5`.
        public init(v0: Vector,
                    v1: Vector,
                    v2: Vector,
                    v3: Vector,
                    v4: Vector,
                    v5: Vector) {
            
            self.v0 = v0
            self.v1 = v1
            self.v2 = v2
            self.v3 = v3
            self.v4 = v4
            self.v5 = v5
            self.v6 = v0.mid(v1)
            self.v7 = v1.mid(v2)
            self.v8 = v2.mid(v3)
            self.v9 = v3.mid(v4)
            self.v10 = v4.mid(v5)
            self.v11 = v5.mid(v0)
        }
        
        /// The vertices of a division of the stencil.
        ///
        /// Each division is one of the twelve triangles that subdivide the stencil.
        ///
        /// - Parameter division: The division to look up.
        /// - Returns: The vertices that make up the division.
        ///
        /// ```swift
        /// let vertices = stencil.division(.d0) // [.center, .v0, .v1]
        /// ```
        public func division(_ division: Division) -> [Vertex] {
            
            switch division {
                
            case .d0: [.center, .v0, .v6]
            case .d1: [.center, .v6, .v1]
            case .d2: [.center, .v1, .v7]
            case .d3: [.center, .v7, .v2]
            case .d4: [.center, .v2, .v8]
            case .d5: [.center, .v8, .v3]
            case .d6: [.center, .v3, .v9]
            case .d7: [.center, .v9, .v4]
            case .d8: [.center, .v4, .v10]
            case .d9: [.center, .v10, .v5]
            case .d10: [.center, .v5, .v11]
            case .d11: [.center, .v11, .v0]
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
            case .center: center
            }
        }
    }
    
    /// The stencil of the hexagon at a given scale.
    ///
    /// - Parameters:
    ///   - scale: The scale to stencil the hexagon at.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: The subdivided geometric representation of the hexagon.
    ///
    /// ```swift
    /// let stencil = hexagon.stencil(.chunk, 1.0)
    /// ```
    func stencil(_ scale: Scale,
                 _ lattice: Double = 1.0) -> Stencil {
        
        .init(v0: .init(vertex(.c0,
                               scale),
                        lattice),
              v1: .init(vertex(.c1,
                               scale),
                        lattice),
              v2: .init(vertex(.c2,
                               scale),
                        lattice),
              v3: .init(vertex(.c3,
                               scale),
                        lattice),
              v4: .init(vertex(.c4,
                               scale),
                        lattice),
              v5: .init(vertex(.c5,
                               scale),
                        lattice))
    }
}

// MARK: Vertex

public extension Hexagon {
    
    /// A vertex on a hexagonal lattice.
    ///
    /// Hexagon vertices use the same integer coordinate space as hexagons. The invariant of a
    /// vertex is `x + y + z == 1` or `x + y + z == -1`, alternating between adjacent
    /// vertices.
    ///
    /// ```swift
    /// let vertex = Hexagon.Vertex(1, 0, -1)
    ///
    /// let hexagons = vertex.tiles // 3 hexagons
    /// let vertices = vertex.vertices // 3 vertices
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
        
        /// The hexagons adjacent to the vertex.
        ///
        /// - Returns: The three hexagons that share the vertex.
        public var tiles: [Hexagon] {
            
            [.init(x, y, z) + (equalToOne ? -.unitX : .unitX),
             .init(x, y, z) + (equalToOne ? -.unitY : .unitY),
             .init(x, y, z) + (equalToOne ? -.unitZ : .unitZ)]
        }
        
        /// The lattice vertices adjacent to the vertex.
        ///
        /// - Returns: The three lattice vertices adjacent to the vertex.
        public var vertices: [Self] {
            
            [self + ((.unitY + .unitZ) * (equalToOne ? -1 : 1)),
             self + ((.unitX + .unitZ) * (equalToOne ? -1 : 1)),
             self + ((.unitX + .unitY) * (equalToOne ? -1 : 1))]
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
