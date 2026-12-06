//
//  Sieve.swift
//  Deltille
//
//  Created by Zack Brown on 30/07/2026.
//

import Euclid

// MARK: Sieve

/// The tile and vertex set of a tile at a given scale.
///
/// A sieve describes the tiles and lattice vertices that make up a tile at a coarser scale,
/// in grid space. Use ``Tile/sieve(_:)`` to obtain the sieve of a tile.
///
/// ```swift
/// let sieve = triangle.sieve(.chunk)
///
/// let triangles = sieve.tiles // 16 triangles
/// let vertices = sieve.vertices // 15 vertices
/// ```
public protocol Sieve: Sendable {
    
    /// The tile type of the sieve.
    associatedtype T: Tile
    
    /// The vertex type of the tile.
    associatedtype V: Vertex
    
    /// The tile the sieve was generated from.
    var origin: T { get }
    
    /// The scale of the sieve.
    var scale: Scale { get }
    
    /// The tiles that make up the sieve.
    var tiles: Set<T> { get }
    
    /// The lattice vertices that make up the sieve.
    var vertices: Set<V> { get }
}
