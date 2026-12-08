//
//  Corner.swift
//  Deltille
//
//  Created by Zack Brown on 23/05/2024.
//

// MARK: Corner

/// A corner of a tile.
///
/// Corners are modeled as `CaseIterable` enums with a raw `Int` value, one case per corner of
/// the tile. For example ``Hexagon/Corner`` defines `c0` through `c5` and ``Triangle/Corner``
/// defines `c0` through `c2`.
///
/// Each corner exposes the neighbouring corners and edges it is adjacent to, which makes it
/// possible to traverse the perimeter of a tile.
///
/// ```swift
/// let corner = Hexagon.Corner.c0
///
/// corner.corners // [.c1, .c5]
/// corner.edges // [.e0, .e5]
/// ```
public protocol Corner: CaseIterable, Codable, Hashable, Identifiable, Sendable, RawRepresentable {
    
    /// The edge type of the tile the corner belongs to.
    associatedtype E: Edge
    
    /// Creates a corner from its raw value.
    ///
    /// - Parameter rawValue: The raw value of the corner.
    /// - Returns: The corner with the given raw value, or `nil` if the raw value is out of range.
    init?(rawValue: Int)
    
    /// The neighbouring corners adjacent to this corner.
    var corners: [Self] { get }
    
    /// The edges adjacent to this corner.
    var edges: [E] { get }
}
