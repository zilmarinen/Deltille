//
//  Tile.swift
//  Deltille
//
//  Created by Zack Brown on 27/11/2024.
//

import Collections
import Euclid

// MARK: Tile

/// A tile on a hexagonal or triangular lattice.
///
/// `Tile` is the core protocol of Deltille. Both ``Hexagon`` and ``Triangle`` conform to it,
/// exposing their associated types as nested types (for example ``Hexagon/Vertex`` and
/// ``Triangle/Rotation``).
///
/// A tile is a point in grid space (see ``Coordinate``) with a geometric representation in
/// world space. Tiles define their neighbours, corners, edges, vertices, rotations and the
/// mapping between the ``Scale`` hierarchy of tile, chunk and region.
///
/// ```swift
/// let hexagon = Hexagon(1, -1, 0)
///
/// let neighbours = hexagon.adjacent
/// let vertex = hexagon.vertex(.c0, .tile)
/// ```
public protocol Tile: Coordinate, Rotatable {
    
    /// The corner type of the tile.
    associatedtype C: Corner
    
    /// The dual tile type of the tile.
    ///
    /// The dual of a ``Hexagon`` is a ``Triangle`` and vice versa.
    associatedtype D: Tile
    
    /// The edge type of the tile.
    associatedtype E: Edge
    
    /// The sieve type of the tile.
    associatedtype SI: Sieve
    
    /// The stencil type of the tile.
    associatedtype ST: Stencil
    
    /// The vertex type of the tile.
    associatedtype V: Vertex
    
    /// The size parameter of the tile for a given scale.
    ///
    /// The size drives the geometric representation of the tile at that scale. For a
    /// ``Hexagon`` the sizes are `1`, `3` and `7` for ``Scale/tile``, ``Scale/chunk`` and
    /// ``Scale/region`` respectively. For a ``Triangle`` the sizes are `1`, `7` and `31`.
    ///
    /// - Parameter scale: The scale to look up the size for.
    /// - Returns: The size parameter of the tile at the given scale.
    static func size(for scale: Scale) -> Int
    
    /// The neighbouring tiles of the tile, one per edge.
    var adjacent: OrderedSet<Self> { get }
    
    /// The corners of the tile.
    var corners: OrderedSet<C> { get }
    
    /// The edges of the tile.
    var edges: OrderedSet<E> { get }
    
    /// The lattice vertex at the centre of the tile.
    var vertex: V { get }
    
    /// Creates a tile from a position in world space.
    ///
    /// The vector is interpreted on the `xz` plane of the lattice at the given lattice size
    /// and converted to the tile that contains it.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - lattice: The size of a single tile in world space.
    ///
    /// ```swift
    /// let hexagon = Hexagon(Vector(1.5, 0, 0.8), 1.0)
    /// ```
    init(_ vector: Vector,
         _ lattice: Double)
    
    /// Determines whether a world-space vector lies within the tile.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - scale: The scale at which to evaluate containment.
    ///   - lattice: The size of a single tile in world space.
    /// - Returns: `true` if the vector lies within the tile.
    ///
    /// ```swift
    /// let inside = hexagon.contains(Vector(0.5, 0, 0.5), .tile, 1.0)
    /// ```
    func contains(_ vector: Vector,
                  _ scale: Scale,
                  _ lattice: Double) -> Bool
    
    /// The centre of the tile in world space at the given scale.
    ///
    /// The centre is relative to the space the tile is parented to: tiles and regions sit
    /// directly in world space, while chunks are parented to the region that contains them.
    ///
    /// - Parameters:
    ///   - scale: The scale of the tile.
    ///   - lattice: The size of a single tile in world space.
    /// - Returns: The centre of the tile in world space.
    ///
    /// ```swift
    /// let center = hexagon.center(.tile, 1.0)
    /// ```
    func center(_ scale: Scale,
                _ lattice: Double) -> Vector
    
    /// All tiles within a distance of the tile.
    ///
    /// - Parameter radius: The radius of the disc in tiles.
    /// - Returns: A set of tiles within the given radius, including the tile itself.
    ///
    /// ```swift
    /// let disc = hexagon.disc(2) // 19 hexagons
    /// ```
    func disc(_ radius: Int) -> Set<Self>
    
    /// The neighbouring tile across the given edge.
    ///
    /// - Parameter edge: The edge of the tile.
    /// - Returns: The tile that shares the given edge.
    ///
    /// ```swift
    /// let neighbour = hexagon.neighbour(.e0) // Hexagon(1, 0, -1)
    /// ```
    func neighbour(_ edge: E) -> Self
    
    /// The lattice vertex at the given corner of the tile.
    ///
    /// - Parameters:
    ///   - corner: The corner of the tile.
    ///   - scale: The scale at which to evaluate the vertex.
    /// - Returns: The lattice vertex at the given corner.
    ///
    /// ```swift
    /// let vertex = hexagon.vertex(.c0, .chunk)
    /// ```
    func vertex(_ corner: C,
                _ scale: Scale) -> V
    
    /// The lattice vertices at every corner of the tile.
    ///
    /// - Parameter scale: The scale at which to evaluate the vertices.
    /// - Returns: The ordered set of lattice vertices at the corners of the tile.
    ///
    /// ```swift
    /// let vertices = hexagon.vertices(.tile)
    /// ```
    func vertices(_ scale: Scale) -> OrderedSet<V>
    
    /// The corner of the tile that a lattice vertex belongs to, if any.
    ///
    /// - Parameters:
    ///   - vertex: The lattice vertex to look up.
    ///   - scale: The scale at which to evaluate the corner.
    /// - Returns: The matching corner, or `nil` if the vertex is not a corner of the tile.
    ///
    /// ```swift
    /// let corner = hexagon.corner(hexagon.vertex(.c2, .tile), .tile) // .c2
    /// ```
    func corner(_ vertex: V,
                _ scale: Scale) -> C?
    
    /// The closest lattice vertex to a position in world space.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - scale: The scale at which to evaluate the vertices.
    ///   - lattice: The size of a single tile in world space.
    /// - Returns: The lattice vertex closest to the vector.
    ///
    /// ```swift
    /// let vertex = hexagon.closest(vertex: Vector(0.2, 0, 0.4), .tile, 1.0)
    /// ```
    func closest(vertex vector: Vector,
                 _ scale: Scale,
                 _ lattice: Double) -> V
    
    /// The child tile of the tile at a finer scale.
    ///
    /// - Parameter size: The size of the subdivision.
    /// - Returns: The child tile at the finer scale.
    ///
    /// ```swift
    /// let tile = chunk.transpose(.chunk, .tile)
    /// ```
    func child(_ size: Int) -> Self
    
    /// The parent tile of the tile at a coarser scale.
    ///
    /// - Parameter size: The size of the subdivision.
    /// - Returns: The parent tile at the coarser scale.
    ///
    /// ```swift
    /// let chunk = hexagon.transpose(.tile, .chunk)
    /// ```
    func parent(_ size: Int) -> Self
    
    /// The tile transposed between two scales.
    ///
    /// Transposing a tile between scales maps it to the corresponding tile of the target
    /// scale that contains it. Transposing between the same scale returns the tile unchanged.
    ///
    /// - Parameters:
    ///   - from: The scale of the tile.
    ///   - to: The scale to transpose the tile to.
    /// - Returns: The tile at the target scale.
    ///
    /// ```swift
    /// let hexagon = Hexagon(2, -2, 0)
    /// let chunk = hexagon.transpose(.tile, .chunk)
    /// ```
    func transpose(_ from: Scale,
                   _ to: Scale) -> Self
    
    /// The sieve of the tile at a given scale.
    ///
    /// - Parameter scale: The scale to sieve the tile at.
    /// - Returns: The tile and vertex set for the given scale.
    ///
    /// ```swift
    /// let sieve = hexagon.sieve(.chunk)
    /// ```
    func sieve(_ scale: Scale) -> SI
    
    /// The stencil of the tile at a given scale.
    ///
    /// - Parameters:
    ///   - scale: The scale to stencil the tile at.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: The subdivided geometric representation of the tile.
    ///
    /// ```swift
    /// let stencil = hexagon.stencil(.tile, 1.0)
    /// ```
    func stencil(_ scale: Scale,
                 _ lattice: Double) -> ST
}

public extension Tile {
    
    /// The neighbouring tiles of the tile, one per edge.
    ///
    /// This is the default implementation of ``adjacent``.
    var adjacent: OrderedSet<Self> {
        
        OrderedSet(edges.map {
            
            neighbour($0)
        })
    }
    
    /// The corners of the tile.
    ///
    /// This is the default implementation of ``corners``.
    var corners: OrderedSet<C> {
        
        OrderedSet(C.allCases)
    }
    
    /// The edges of the tile.
    ///
    /// This is the default implementation of ``edges``.
    var edges: OrderedSet<E> {
        
        OrderedSet(E.allCases)
    }
    
    /// The lattice vertex at the centre of the tile.
    ///
    /// This is the default implementation of ``vertex``.
    var vertex: V {
        
        .init(x, y, z)
    }
}

public extension Tile {
    
    /// The closest lattice vertex to a position in world space.
    ///
    /// This is the default implementation of ``closest(vertex:_:_:)``. It compares the
    /// world-space positions of the tile's vertices at the given scale.
    ///
    /// - Parameters:
    ///   - vector: A position in world space.
    ///   - scale: The scale at which to evaluate the vertices. Defaults to ``Scale/default``.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: The lattice vertex closest to the vector.
    ///
    /// ```swift
    /// let vertex = hexagon.closest(vertex: Vector(0.2, 0, 0.4))
    /// ```
    func closest(vertex vector: Vector,
                 _ scale: Scale = .default,
                 _ lattice: Double = 1.0) -> V {
        
        let vertices = vertices(scale)
        
        var distance = Double.greatestFiniteMagnitude
        var closest = vertices.first!
        
        for match in vertices {
            
            let vertex = match.vector(lattice)
            
            let length = (vertex - vector).length
            
            if length < distance {
                
                closest = match
                
                distance = length
            }
        }
        
        return closest
    }
    
    /// The corner of the tile that a lattice vertex belongs to, if any.
    ///
    /// This is the default implementation of ``corner(_:_:)``.
    ///
    /// - Parameters:
    ///   - vertex: The lattice vertex to look up.
    ///   - scale: The scale at which to evaluate the corner. Defaults to ``Scale/default``.
    /// - Returns: The matching corner, or `nil` if the vertex is not a corner of the tile.
    ///
    /// ```swift
    /// let corner = hexagon.corner(hexagon.vertex(.c2, .tile)) // .c2
    /// ```
    func corner(_ vertex: V,
                _ scale: Scale = .default) -> C? {
        
        let pairs = zip(corners,
                        vertices(scale))
        
        for (corner, match) in pairs {
            
            guard vertex == match else { continue }
            
            return corner
        }
        
        return nil
    }
    
    /// The centre of the tile in world space at the given scale.
    ///
    /// This is the default implementation of ``center(_:_:)``. The centre is relative to the
    /// space the tile is parented to: tiles and regions sit directly in world space, while
    /// chunks are parented to the region that contains them.
    ///
    /// - Parameters:
    ///   - scale: The scale of the tile. Defaults to ``Scale/default``.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    /// - Returns: The centre of the tile in world space.
    ///
    /// ```swift
    /// let center = hexagon.center(.tile)
    /// ```
    func center(_ scale: Scale = .default,
                _ lattice: Double = 1.0) -> Vector {
        
        switch scale {
            
        case .tile:
            
            // tiles are in world space
            return vertex.vector(lattice)
            
        case .chunk:
            
            // chunks are parented to the region
            let origin = transpose(.chunk, .tile)
            let parent = transpose(.chunk, .region)
            let offset = parent.transpose(.region, .tile)
            
            return origin.vertex.vector(lattice) - offset.vertex.vector(lattice)
            
        case .region:
            
            // regions are in world space
            return transpose(.region, .tile).vertex.vector(lattice)
        }
    }
    
    /// The lattice vertices at every corner of the tile.
    ///
    /// This is the default implementation of ``vertices(_:)``.
    ///
    /// - Parameter scale: The scale at which to evaluate the vertices. Defaults to
    /// ``Scale/default``.
    /// - Returns: The ordered set of lattice vertices at the corners of the tile.
    ///
    /// ```swift
    /// let vertices = hexagon.vertices(.chunk)
    /// ```
    func vertices(_ scale: Scale = .default) -> OrderedSet<V> {
        
        OrderedSet(corners.map {
            
            vertex($0,
                   scale)
        })
    }
}

public extension Collection where Element: Tile, Element.V: Vertex {
    
    /// The world-space bounds that enclose every vertex of the collection.
    ///
    /// - Parameters:
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    ///   - scale: The scale at which to evaluate the vertices. Defaults to ``Scale/default``.
    /// - Returns: The bounds enclosing the world-space positions of every vertex.
    ///
    /// ```swift
    /// let tiles: [Hexagon] = [.zero, .unitX]
    /// let bounds = tiles.bounds(1.0, .tile)
    /// ```
    func bounds(_ lattice: Double = 1.0,
                _ scale: Scale = .default) -> Bounds {
        
        var min = Vector.zero
        var max = Vector.zero
        
        forEach {
            
            for vertex in $0.vertices(scale) {
                
                let position = vertex.vector(lattice)
                
                min.x = min.x < position.x ? min.x : position.x
                min.z = min.z < position.z ? min.z : position.z
                max.x = max.x > position.x ? max.x : position.x
                max.z = max.z > position.z ? max.z : position.z
            }
        }
        
        return .init(min: min,
                     max: max)
    }
    
    /// The collection transposed between two scales.
    ///
    /// - Parameters:
    ///   - from: The scale of the tiles.
    ///   - to: The scale to transpose the tiles to.
    /// - Returns: The set of tiles at the target scale.
    ///
    /// ```swift
    /// let tiles: [Hexagon] = [.zero, .unitX]
    /// let chunks = tiles.transpose(.tile, .chunk)
    /// ```
    func transpose(_ from: Scale,
                   _ to: Scale) -> Set<Element> {
        Set(map {
            
            $0.transpose(from,
                         to)
        })
    }
    
    /// The unique tiles of the collection transposed between two scales.
    ///
    /// - Parameters:
    ///   - from: The scale of the tiles.
    ///   - to: The scale to transpose the tiles to.
    /// - Returns: The set of unique tiles at the target scale.
    ///
    /// ```swift
    /// let tiles: [Hexagon] = [.zero, .unitX]
    /// let chunks = tiles.unique(.tile, .chunk)
    /// ```
    func unique(_ from: Scale,
                _ to: Scale) -> Set<Element> {
        
        Set(transpose(from,
                      to))
    }
}
