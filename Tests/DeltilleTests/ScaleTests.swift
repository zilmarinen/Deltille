//
//  ScaleTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

@testable import Deltille
import Testing

struct ScaleTests {
    
    // MARK: Default
    
    @Test
    func scaleDefault() {
        
        #expect(Scale.default == .tile)
    }
    
    // MARK: ID
    
    @Test
    func scaleIDs() {
        
        #expect(Scale.tile.id == "Tile")
        
        #expect(Scale.chunk.id == "Chunk")
        
        #expect(Scale.region.id == "Region")
    }
    
    // MARK: Raw Value
    
    @Test
    func scaleRawValues() {
        
        #expect(Scale.tile.rawValue == 0)
        
        #expect(Scale.chunk.rawValue == 1)
        
        #expect(Scale.region.rawValue == 2)
    }
}
