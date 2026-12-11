//
//  RotationTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

@testable import Deltille
import Testing

struct RotationTests {
    
    private let precision = 0.0001
    
    // MARK: Hexagon
    
    @Test
    func hexagonIdentity() {
        
        let rotation = Hexagon.Rotation.identity
        
        #expect(rotation.turns == 0)
        
        #expect(rotation.radians.isEqual(to: 0.0,
                                         withPrecision: precision))
    }
    
    @Test
    func hexagonClockwise() {
        
        let rotation = Hexagon.Rotation.clockwise
        
        #expect(rotation.turns == 1)
        
        #expect(rotation.radians.isEqual(to: Double.tau / 6.0,
                                         withPrecision: precision))
    }
    
    @Test
    func hexagonCounterClockwise() {
        
        let rotation = Hexagon.Rotation.counterClockwise
        
        #expect(rotation.turns == 5)
        
        #expect(rotation.radians.isEqual(to: Double.tau / 6.0 * 5.0,
                                         withPrecision: precision))
    }
    
    @Test
    func hexagonWrap() {
        
        #expect(Hexagon.Rotation.wrap(0) == 0)
        
        #expect(Hexagon.Rotation.wrap(1) == 1)
        
        #expect(Hexagon.Rotation.wrap(5) == 5)
        
        #expect(Hexagon.Rotation.wrap(6) == 0)
        
        #expect(Hexagon.Rotation.wrap(7) == 1)
        
        #expect(Hexagon.Rotation.wrap(-1) == 5)
        
        #expect(Hexagon.Rotation.wrap(-7) == 5)
    }
    
    @Test
    func hexagonInitWraps() {
        
        #expect(Hexagon.Rotation(7).turns == 1)
        
        #expect(Hexagon.Rotation(-1).turns == 5)
    }
    
    // MARK: Triangle
    
    @Test
    func triangleIdentity() {
        
        let rotation = Triangle.Rotation.identity
        
        #expect(rotation.turns == 0)
        
        #expect(rotation.radians.isEqual(to: 0.0,
                                         withPrecision: precision))
    }
    
    @Test
    func triangleClockwise() {
        
        let rotation = Triangle.Rotation.clockwise
        
        #expect(rotation.turns == 1)
        
        #expect(rotation.radians.isEqual(to: Double.tau / 3.0,
                                         withPrecision: precision))
    }
    
    @Test
    func triangleCounterClockwise() {
        
        let rotation = Triangle.Rotation.counterClockwise
        
        #expect(rotation.turns == 2)
        
        #expect(rotation.radians.isEqual(to: Double.tau / 3.0 * 2.0,
                                         withPrecision: precision))
    }
    
    @Test
    func triangleWrap() {
        
        #expect(Triangle.Rotation.wrap(0) == 0)
        
        #expect(Triangle.Rotation.wrap(1) == 1)
        
        #expect(Triangle.Rotation.wrap(2) == 2)
        
        #expect(Triangle.Rotation.wrap(3) == 0)
        
        #expect(Triangle.Rotation.wrap(4) == 1)
        
        #expect(Triangle.Rotation.wrap(-1) == 2)
        
        #expect(Triangle.Rotation.wrap(-4) == 2)
    }
    
    @Test
    func triangleInitWraps() {
        
        #expect(Triangle.Rotation(4).turns == 1)
        
        #expect(Triangle.Rotation(-1).turns == 2)
    }
}
