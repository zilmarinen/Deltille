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
}
