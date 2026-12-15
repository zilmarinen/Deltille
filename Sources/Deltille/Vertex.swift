//
//  Vertex.swift
//  Deltille
//
//  Created by Zack Brown on 27/11/2024.
//

import Euclid

// MARK: Vertex

/// A vertex on a lattice.
///
/// Vertices are the points where tiles meet. Each vertex exposes the tiles and vertices that
/// are adjacent to it, which makes it possible to traverse the lattice.
///
/// ```swift
/// let vertex = Hexagon.Vertex(1, 0, -1)
///
/// let tiles = vertex.tiles // 3 hexagons
/// let vertices = vertex.vertices // 3 vertices
/// let vector = vertex.vector(1.0)
/// ```
public protocol Vertex: Coordinate {
    
    /// The tile type of the lattice the vertex belongs to.
    associatedtype T: Tile
    
    /// The tiles adjacent to the vertex.
    var tiles: [T] { get }
    
    /// The lattice vertices adjacent to the vertex.
    var vertices: [Self] { get }
    
    /// The position of the vertex in world space.
    ///
    /// - Parameter lattice: The size of a single tile in world space.
    /// - Returns: The position of the vertex on the `xz` plane.
    ///
    /// ```swift
    /// let vector = vertex.vector(1.0)
    /// ```
    func vector(_ lattice: Double) -> Vector
}

public extension Collection where Element: Vertex, Element.T: Tile {
    
    /// The unique tiles adjacent to every vertex in the collection.
    ///
    /// - Returns: The set of unique tiles adjacent to each vertex in the collection.
    ///
    /// ```swift
    /// let vertices: [Hexagon.Vertex] = [Hexagon.Vertex(1, 0, -1),
    ///                                   Hexagon.Vertex(0, 1, -1)]
    /// let tiles = vertices.tiles
    /// ```
    var tiles: Set<Element.T> {
        
        Set(flatMap {
            
            $0.tiles
        })
    }
}
