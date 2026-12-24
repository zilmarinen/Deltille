//
//  VectorTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

@testable import Deltille
import Euclid
import Testing

struct VectorTests {
    
    // MARK: ID
    
    @Test
    func vectorID() {
        
        #expect(Vector(1, 2, 3).id == "[1.0, 2.0, 3.0]")
        
        #expect(Vector.zero.id == "[0.0, 0.0, 0.0]")
    }
    
    // MARK: Mid
    
    @Test
    func vectorMid() {
        
        #expect(Vector(0, 0, 0).mid(Vector(2, 0, 2)) == Vector(1, 0, 1))
        
        #expect(Vector(1, -1, 0).mid(Vector.zero) == Vector(0.5, -0.5, 0))
    }
}
