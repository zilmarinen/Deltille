//
//  Scale.swift
//  Deltille
//
//  Created by Zack Brown on 23/05/2024.
//

import Foundation

// MARK: Scale

/// The scale of a tile within the scale hierarchy.
///
/// The scale hierarchy groups tiles into progressively larger collections:
///
/// - ``tile`` — a single tile
/// - ``chunk`` — a collection of tiles (19 for a ``Hexagon``, 16 for a ``Triangle``)
/// - ``region`` — a collection of chunks (133 for a ``Hexagon``, 256 for a ``Triangle``)
///
/// ```swift
/// let scale: Scale = .chunk
///
/// scale.id // "Chunk"
/// ```
public enum Scale: Int, Codable, Hashable, Identifiable, Sendable {
    
    /// The default scale: ``tile``.
    public static let `default` = Self.tile
    
    /// A single tile.
    case tile
    
    /// A collection of tiles.
    case chunk
    
    /// A collection of chunks.
    case region
    
    /// A stable string representation of the scale.
    public var id: String {
        
        switch self {
            
        case .tile: "Tile"
        case .chunk: "Chunk"
        case .region: "Region"
        }
    }
}
