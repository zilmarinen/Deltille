//
//  Edge.swift
//  Deltille
//
//  Created by Zack Brown on 24/05/2024.
//

// MARK: Edge

/// An edge of a tile.
///
/// Edges are modeled as `CaseIterable` enums with a raw `Int` value, one case per edge of the
/// tile. For example ``Hexagon/Edge`` defines `e0` through `e5` and ``Triangle/Edge`` defines
/// `e0` through `e2`.
///
/// Each edge exposes the corners that form it and the neighbouring edges it is adjacent to,
/// which makes it possible to traverse the perimeter of a tile.
///
/// ```swift
/// let edge = Hexagon.Edge.e0
///
/// edge.corners // [.c1, .c0]
/// edge.edges // [.e1, .e5]
/// ```
public protocol Edge: CaseIterable, Codable, Hashable, Identifiable, Sendable {
    
    /// The corner type of the tile the edge belongs to.
    associatedtype C: Corner
    
    /// Creates an edge from its raw value.
    ///
    /// - Parameter rawValue: The raw value of the edge.
    /// - Returns: The edge with the given raw value, or `nil` if the raw value is out of range.
    init?(rawValue: Int)
    
    /// The corners that form this edge.
    var corners: [C] { get }
    
    /// The neighbouring edges adjacent to this edge.
    var edges: [Self] { get }
}
