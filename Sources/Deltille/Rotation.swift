//
//  Rotation.swift
//  Deltille
//
//  Created by Zack Brown on 24/05/2024.
//

// MARK: Rotation

/// A rotation around the world origin in fixed-step turns.
///
/// A rotation is a count of turns, wrapped to the range `0..<turns`. The number of turns in a
/// full rotation depends on the tile type: a ``Hexagon`` rotates in six turns of 60 degrees
/// and a ``Triangle`` rotates in three turns of 120 degrees.
///
/// ```swift
/// let clockwise = Hexagon.Rotation(1)
/// let counterClockwise = Hexagon.Rotation(-1)
///
/// clockwise.turns // 1
/// clockwise.radians // pi / 3
/// ```
public protocol Rotation: Codable, Hashable, Sendable {
    
    /// The total number of turns in a full rotation.
    static var turns: Int { get }
    
    /// Wraps a turn count into the range `0..<turns`.
    ///
    /// - Parameter turns: The turn count to wrap.
    /// - Returns: The equivalent turn count in the range `0..<turns`.
    static func wrap(_ turns: Int) -> Int
    
    /// Creates a rotation from a turn count.
    ///
    /// The turn count is wrapped into the range `0..<turns`, so negative and out-of-range
    /// values are normalised.
    ///
    /// - Parameter turns: The number of clockwise turns.
    init(_ turns: Int)
    
    /// The number of clockwise turns, wrapped into the range `0..<turns`.
    var turns: Int { get }
    
    /// The rotation expressed in radians.
    var radians: Double { get }
}

public extension Rotation {
    
    /// The identity rotation: zero turns.
    static var identity: Self { .init(0) }
    
    /// A single clockwise turn.
    static var clockwise: Self { .init(1) }
    
    /// A single counter-clockwise turn.
    static var counterClockwise: Self { .init(-1) }
    
    /// Wraps a turn count into the range `0..<turns`.
    ///
    /// This is the default implementation of ``wrap(_:)``.
    ///
    /// - Parameter turns: The turn count to wrap.
    /// - Returns: The equivalent turn count in the range `0..<turns`.
    ///
    /// ```swift
    /// Hexagon.Rotation.wrap(-1) // 5
    /// ```
    static func wrap(_ turns: Int) -> Int {
        
        ((turns % Self.turns) + Self.turns) % Self.turns
    }
    
    /// The rotation expressed in radians.
    ///
    /// This is the default implementation of ``radians``.
    ///
    /// - Returns: `2 * pi / turns * turns`, where the first `turns` is the total number of
    /// turns in a full rotation and the second is the wrapped turn count.
    var radians: Double {
        
        (.tau / Double(Self.turns)) * Double(turns)
    }
}

// MARK: Rotatable

/// A type that can be rotated.
///
/// Conforming types define how a rotation is applied to themselves. Both ``Tile`` and
/// ``Footprint`` conform to `Rotatable`.
public protocol Rotatable {
    
    /// The rotation type of the conforming type.
    associatedtype R = Rotation
    
    /// Rotates the type by the given rotation.
    ///
    /// - Parameter rotation: The rotation to apply.
    /// - Returns: The rotated type.
    ///
    /// ```swift
    /// let rotated = hexagon.rotate(.clockwise)
    /// ```
    func rotate(_ rotation: R) -> Self
}
