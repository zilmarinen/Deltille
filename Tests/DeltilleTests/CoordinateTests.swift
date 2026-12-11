//
//  CoordinateTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

@testable import Deltille
import Testing

struct CoordinateTests {
    
    // MARK: ID
    
    @Test
    func hexagonID() {
        
        #expect(Hexagon(1, -2, 1).id == "[1, -2, 1]")
    }
    
    @Test
    func triangleID() {
        
        #expect(Triangle(-3, 2, 0).id == "[-3, 2, 0]")
    }
    
    // MARK: Sum
    
    @Test
    func sum() {
        
        #expect(Hexagon(1, -2, 1).sum == 0)
        
        #expect(Triangle(0, 1, -1).sum == 0)
        
        #expect(Triangle(0, 0, -1).sum == -1)
        
        #expect(Hexagon.Vertex(-12, 7, 6).sum == 1)
    }
    
    @Test
    func equalToZero() {
        
        #expect(Hexagon.zero.equalToZero)
        
        #expect(!Hexagon(2, 0, -1).equalToZero)
    }
    
    @Test
    func equalToOne() {
        
        #expect(Hexagon.Vertex(-12, 7, 6).equalToOne)
        
        #expect(!Hexagon.zero.equalToOne)
    }
    
    @Test
    func equalToNegativeOne() {
        
        #expect(Triangle(0, 0, -1).equalToNegativeOne)
        
        #expect(!Triangle.zero.equalToNegativeOne)
    }
    
    // MARK: XYZ
    
    @Test
    func xyz() {
        
        #expect(Hexagon(1, -2, 1).xyz == (x: 1,
                                          y: -2,
                                          z: 1))
    }
    
    // MARK: Copy
    
    @Test
    func copyInit() {
        
        #expect(Hexagon(Hexagon(1, -2, 1)) == Hexagon(1, -2, 1))
        
        #expect(Triangle(Triangle(0, 0, -1)) == Triangle(0, 0, -1))
        
        #expect(Hexagon(Hexagon.Vertex(-12, 7, 6)) == Hexagon(-12, 7, 6))
    }
}
