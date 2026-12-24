//
//  Footprint.swift
//  Deltille
//
//  Created by Zack Brown on 24/05/2024.
//

import Euclid

// MARK: Footprint

/// A collection of tiles anchored at an origin.
///
/// A footprint describes a shape on the lattice, such as the tiles occupied by a building or
/// the footprint of a mesh. The ``origin`` anchors the footprint and ``tiles`` describes the
/// additional tiles that make up the shape.
///
/// Footprints can be rotated around their origin, intersected with other footprints or tiles,
/// and expanded to a perimeter at a given size.
///
/// ```swift
/// let tiles: [Triangle] = [-.unitX,
///                          -.unitY,
///                          -.unitZ]
///
/// let footprint = Triangle.Footprint(.zero, tiles)
///
/// let rotated = footprint.rotate(.init(-1))
/// let perimeter = rotated.perimeter(1)
/// ```
public protocol Footprint: Codable, Hashable, Rotatable, Sendable where T.V == V {
    
    /// The tile type of the footprint.
    associatedtype T: Tile
    
    /// The vertex type of the tile.
    associatedtype V: Vertex
    
    /// The tile that anchors the footprint.
    var origin: T { get }
    
    /// The tiles that make up the footprint, excluding the origin.
    var tiles: Set<T> { get }
    
    /// Every tile of the footprint, including the origin.
    var footprint: Set<T> { get }
    
    /// The tiles that form the perimeter of the footprint.
    ///
    /// - Parameter size: The width of the perimeter in tiles.
    /// - Returns: The tiles that surround the footprint at the given size.
    ///
    /// ```swift
    /// let perimeter = footprint.perimeter(1)
    /// ```
    func perimeter(_ size: Int) -> [T]
    
    /// The unique lattice vertices of the footprint.
    ///
    /// - Parameter scale: The scale at which to evaluate the vertices.
    /// - Returns: The unique vertices of every tile in the footprint.
    ///
    /// ```swift
    /// let vertices = footprint.vertices(.tile)
    /// ```
    func vertices(_ scale: Scale) -> [V]
    
    /// Whether the footprint intersects another footprint.
    ///
    /// - Parameter footprint: The footprint to test for intersection.
    /// - Returns: `true` if any tile of the given footprint, including its origin, is part of
    /// this footprint.
    ///
    /// ```swift
    /// let intersects = footprint.intersects(other)
    /// ```
    func intersects(_ footprint: Self) -> Bool
    
    /// Whether the footprint contains a tile.
    ///
    /// - Parameter tile: The tile to test.
    /// - Returns: `true` if the tile is part of the footprint.
    ///
    /// ```swift
    /// let contains = footprint.intersects(.zero)
    /// ```
    func intersects(_ tile: T) -> Bool
    
    /// The unique tiles of the footprint transposed between two scales.
    ///
    /// Every tile of the footprint, including the origin, is transposed to the target scale.
    ///
    /// - Parameters:
    ///   - from: The scale of the tiles.
    ///   - to: The scale to transpose the tiles to.
    /// - Returns: The unique tiles of the footprint at the target scale.
    ///
    /// ```swift
    /// let tiles = footprint.unique(.tile, .chunk)
    /// ```
    func unique(_ from: Scale,
                _ to: Scale) -> Set<T>
}

public extension Footprint {
    
    /// Every tile of the footprint, including the origin.
    ///
    /// This is the default implementation of ``footprint``.
    var footprint: Set<T> {
        
        tiles.union([origin])
    }
}

public extension Footprint {
    
    /// Whether the footprint intersects another footprint.
    ///
    /// This is the default implementation of ``intersects(_:)``.
    ///
    /// - Parameter footprint: The footprint to test for intersection.
    /// - Returns: `true` if any tile of the given footprint, including its origin, is part of
    /// this footprint.
    func intersects(_ footprint: Self) -> Bool {
        
        for tile in footprint.tiles {
            
            guard !intersects(tile) else { return true }
        }
        
        return intersects(footprint.origin)
    }
    
    /// Whether the footprint contains a tile.
    ///
    /// This is the default implementation of ``intersects(_:)``.
    ///
    /// - Parameter tile: The tile to test.
    /// - Returns: `true` if the tile is part of the footprint.
    func intersects(_ tile: T) -> Bool {
        
        tiles.contains(tile) ||
            tile == origin
    }
    
    /// The tiles that form the perimeter of the footprint.
    ///
    /// This is the default implementation of ``perimeter(_:)``. The perimeter is the surface
    /// of the discs around every tile of the footprint, minus the footprint itself.
    ///
    /// - Parameter size: The width of the perimeter in tiles.
    /// - Returns: The tiles that surround the footprint at the given size.
    func perimeter(_ size: Int) -> [T] {
        
        let surface = Set(footprint.flatMap {
            
            $0.disc(size)
            
        })
        
        return Array(surface.subtracting(footprint))
    }
    
    /// The unique tiles of the footprint transposed between two scales.
    ///
    /// This is the default implementation of ``unique(_:_:)``. Every tile of the footprint,
    /// including the origin, is transposed to the target scale.
    ///
    /// - Parameters:
    ///   - from: The scale of the tiles.
    ///   - to: The scale to transpose the tiles to.
    /// - Returns: The unique tiles of the footprint at the target scale.
    func unique(_ from: Scale,
                _ to: Scale) -> Set<T> {
        
        return footprint.transpose(from,
                                   to)
    }
    
    /// The unique lattice vertices of the footprint.
    ///
    /// This is the default implementation of ``vertices(_:)``.
    ///
    /// - Parameter scale: The scale at which to evaluate the vertices.
    /// - Returns: The unique vertices of every tile in the footprint.
    func vertices(_ scale: Scale) -> [V] {
        
        Array(Set(footprint.flatMap {
            
            $0.vertices(scale)
        }))
    }
}
