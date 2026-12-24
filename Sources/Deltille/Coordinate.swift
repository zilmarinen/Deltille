//
//  Coordinate.swift
//  Deltille
//
//  Created by Zack Brown on 23/05/2024.
//

import Euclid
import Foundation

// MARK: Coordinate

/// A point in integer grid space.
///
/// Every grid-space type in Deltille is described by three integer components, `x`, `y` and `z`.
/// Concrete types must satisfy an invariant on the sum of the components:
///
/// - Hexagon centres: `x + y + z == 0`
/// - Hexagon vertices: `x + y + z == 1` or `x + y + z == -1`
/// - Triangle centres: `x + y + z == 0` (pointy) or `x + y + z == -1` (flat)
/// - Triangle vertices: `x + y + z == 1`
///
/// Use ``equalToZero``, ``equalToOne`` and ``equalToNegativeOne`` to validate a coordinate
/// against the invariant of the type it belongs to.
///
/// ```swift
/// let hexagon = Hexagon(1, -1, 0)
///
/// hexagon.sum // 0
/// hexagon.equalToZero // true
/// ```
public protocol Coordinate: Codable, Equatable, Hashable, Identifiable, Sendable {
    
    /// The `x` component of the coordinate.
    var x: Int { get }
    
    /// The `y` component of the coordinate.
    var y: Int { get }
    
    /// The `z` component of the coordinate.
    var z: Int { get }
    
    /// Creates a coordinate from its integer components.
    ///
    /// - Parameters:
    ///   - x: The `x` component.
    ///   - y: The `y` component.
    ///   - z: The `z` component.
    init(_ x: Int,
         _ y: Int,
         _ z: Int)
    
    /// Creates a coordinate by copying the components of another coordinate.
    ///
    /// - Parameter coordinate: The coordinate to copy the components from.
    init(_ coordinate: any Coordinate)
    
    /// A stable string representation of the coordinate, formatted as `[x, y, z]`.
    var id: String { get }
    
    /// The sum of the components: `x + y + z`.
    var sum: Int { get }
    
    /// Whether the sum of the components is equal to zero.
    var equalToZero: Bool { get }
    
    /// Whether the sum of the components is equal to one.
    var equalToOne: Bool { get }
    
    /// Whether the sum of the components is equal to negative one.
    var equalToNegativeOne: Bool { get }
    
    /// The components as a labeled tuple.
    var xyz: (x: Int,
              y: Int,
              z: Int) { get }
    
    /// The distance between this coordinate and another.
    ///
    /// The default implementation returns the Manhattan distance, the sum of the absolute
    /// differences of each component. ``Hexagon`` overrides this with the hexagonal distance,
    /// which is the Manhattan distance divided by two.
    ///
    /// - Parameter other: The coordinate to measure the distance to.
    /// - Returns: The distance between the two coordinates.
    ///
    /// ```swift
    /// let manhattan = Triangle(1, -1, 0).distance(.zero) // 2
    /// let hexagonal = Hexagon(1, -1, 0).distance(.zero) // 1
    /// ```
    func distance(_ other: Self) -> Int
}

public extension Coordinate {
    
    /// The origin coordinate: `[0, 0, 0]`.
    static var zero: Self {
        
        .init(0, 0, 0)
    }
    
    /// The coordinate `[1, 1, 1]`.
    static var one: Self {
        
        .init(1, 1, 1)
    }
    
    /// The unit coordinate along the `x` axis: `[1, 0, 0]`.
    static var unitX: Self {
        
        .init(1, 0, 0)
    }
    
    /// The unit coordinate along the `y` axis: `[0, 1, 0]`.
    static var unitY: Self {
        
        .init(0, 1, 0)
    }
    
    /// The unit coordinate along the `z` axis: `[0, 0, 1]`.
    static var unitZ: Self {
        
        .init(0, 0, 1)
    }
}

public extension Coordinate {
    
    /// Adds two coordinates component-wise.
    ///
    /// - Parameters:
    ///   - lhs: The left-hand coordinate.
    ///   - rhs: The right-hand coordinate.
    /// - Returns: The component-wise sum of the two coordinates.
    static func + (lhs: Self,
                   rhs: Self) -> Self {
        
        .init(lhs.x + rhs.x,
              lhs.y + rhs.y,
              lhs.z + rhs.z)
    }
    
    /// Subtracts one coordinate from another component-wise.
    ///
    /// - Parameters:
    ///   - lhs: The left-hand coordinate.
    ///   - rhs: The right-hand coordinate.
    /// - Returns: The component-wise difference of the two coordinates.
    static func - (lhs: Self,
                   rhs: Self) -> Self {
        
        .init(lhs.x - rhs.x,
              lhs.y - rhs.y,
              lhs.z - rhs.z)
    }
    
    /// Negates a coordinate component-wise.
    ///
    /// - Parameter rhs: The coordinate to negate.
    /// - Returns: A coordinate with each component negated.
    static prefix func - (rhs: Self) -> Self {
        
        .init(-rhs.x,
              -rhs.y,
              -rhs.z)
    }
    
    /// Scales a coordinate by an integer factor.
    ///
    /// - Parameters:
    ///   - lhs: The coordinate to scale.
    ///   - rhs: The factor to scale by.
    /// - Returns: A coordinate with each component multiplied by the factor.
    static func * (lhs: Self,
                   rhs: Int) -> Self {
        
        .init(lhs.x * rhs,
              lhs.y * rhs,
              lhs.z * rhs)
    }
}

public extension Coordinate {
    
    /// A stable string representation of the coordinate, formatted as `[x, y, z]`.
    var id: String {
        
        "[\(x), \(y), \(z)]"
    }
    
    /// The sum of the components: `x + y + z`.
    var sum: Int {
        
        x + y + z
    }
    
    /// Whether the sum of the components is equal to zero.
    var equalToZero: Bool {
        
        sum == 0
    }
    
    /// Whether the sum of the components is equal to one.
    var equalToOne: Bool {
        
        sum == 1
    }
    
    /// Whether the sum of the components is equal to negative one.
    var equalToNegativeOne: Bool {
        
        sum == -1
    }
    
    /// The components as a labeled tuple.
    var xyz: (x: Int,
              y: Int,
              z: Int) {
        
        (x, y, z)
    }
}

public extension Coordinate {
    
    /// Creates a coordinate by copying the components of another coordinate.
    ///
    /// This is the default implementation of ``Coordinate/init(_:)``.
    ///
    /// - Parameter coordinate: The coordinate to copy the components from.
    init(_ coordinate: any Coordinate) {
        
        self.init(coordinate.x,
                  coordinate.y,
                  coordinate.z)
    }
    
    /// The Manhattan distance between this coordinate and another.
    ///
    /// This is the default implementation of ``distance(_:)``.
    ///
    /// - Parameter other: The coordinate to measure the distance to.
    /// - Returns: The sum of the absolute differences of each component.
    func distance(_ other: Self) -> Int {
        
        abs(x - other.x) + abs(y - other.y) + abs(z - other.z)
    }
}
