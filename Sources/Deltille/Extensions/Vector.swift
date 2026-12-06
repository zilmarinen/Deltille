//
//  Vector.swift
//  Deltille
//
//  Created by Zack Brown on 24/05/2024.
//

import Euclid
import Foundation

// MARK: Vector

extension Vector: @retroactive Identifiable {
    
    /// A stable string representation of the vector, formatted as `[x, y, z]`.
    public var id: String {
        
        "[\(x), \(y), \(z)]"
    }
}

public extension Vector {
    
    /// The midpoint between this vector and another.
    ///
    /// - Parameter lhs: The vector to find the midpoint with.
    /// - Returns: The vector at the midpoint of the two.
    ///
    /// ```swift
    /// let midpoint = Vector(0, 0, 0).mid(Vector(2, 0, 2)) // Vector(1, 0, 1)
    /// ```
    func mid(_ lhs: Self) -> Self {
        
        lerp(lhs, 0.5)
    }
}

// MARK: Hexagon

public extension Vector {
    
    /// Creates a world-space vector from a hexagon lattice vertex.
    ///
    /// The vertex is projected onto the `xz` plane of a flat-topped hexagonal lattice, with
    /// `y` set to zero.
    ///
    /// ```swift
    /// let vertex = Hexagon.Vertex(1, 0, -1)
    /// let vector = Vector(vertex, 1.0)
    /// ```
    ///
    /// - Parameters:
    ///   - vertex: The lattice vertex to convert.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    init(_ vertex: Hexagon.Vertex,
         _ lattice: Double = 1.0) {
        
        let dx = Double(vertex.x)
        let dy = Double(vertex.y)
        let dz = Double(vertex.z)
        
        self.init((dx - 0.5 * dy - 0.5 * dz) * lattice,
                  0.0,
                  ((.sqrt3d2 * dy) - (.sqrt3d2 * dz)) * lattice)
    }
}

// MARK: Triangle

public extension Vector {
    
    /// Creates a world-space vector from a triangle lattice vertex.
    ///
    /// The vertex is projected onto the `xz` plane of a triangular lattice, with `y` set to
    /// zero.
    ///
    /// ```swift
    /// let vertex = Triangle.Vertex(1, 0, 0)
    /// let vector = Vector(vertex, 1.0)
    /// ```
    ///
    /// - Parameters:
    ///   - vertex: The lattice vertex to convert.
    ///   - lattice: The size of a single tile in world space. Defaults to `1.0`.
    init(_ vertex: Triangle.Vertex,
         _ lattice: Double = 1.0) {
        
        let dx = Double(vertex.x)
        let dy = Double(vertex.y)
        let dz = Double(vertex.z)
        
        self.init(((.sqrt3d2 * dy) - (.sqrt3d2 * dz)) * lattice,
                  0.0,
                  (dx - 0.5 * dy - 0.5 * dz) * lattice)
    }
}
