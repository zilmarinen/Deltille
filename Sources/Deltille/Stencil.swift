//
//  Stencil.swift
//  Deltille
//
//  Created by Zack Brown on 24/05/2024.
//

import Euclid

// MARK: Stencil

/// A subdivided geometric representation of a tile in world space.
///
/// A stencil describes the vertices of a tile subdivided into smaller divisions, in world
/// space. Use ``Tile/stencil(_:_:)`` to obtain the stencil of a tile.
///
/// ```swift
/// let stencil = triangle.stencil(.tile)
///
/// let vertices = stencil.perimeter
/// let vector = stencil.vertex(.center)
/// ```
public protocol Stencil: Sendable {
    
    /// The division type of the stencil.
    associatedtype D
    
    /// The vertex type of the stencil.
    associatedtype V
    
    /// The centre of the stencil in world space.
    var center: Vector { get }
    
    /// The perimeter of the stencil in world space.
    var perimeter: [Vector] { get }
    
    /// The vertices of a division of the stencil.
    ///
    /// - Parameter division: The division to look up.
    /// - Returns: The vertices that make up the division.
    ///
    /// ```swift
    /// let vertices = stencil.division(.d0)
    /// ```
    func division(_ division: D) -> [V]
    
    /// The world-space position of a stencil vertex.
    ///
    /// - Parameter vertex: The stencil vertex to look up.
    /// - Returns: The position of the vertex in world space.
    ///
    /// ```swift
    /// let vector = stencil.vertex(.center)
    /// ```
    func vertex(_ vertex: V) -> Vector
}
