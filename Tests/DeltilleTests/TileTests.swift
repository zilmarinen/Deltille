//
//  TileTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct TileTests {
    
    private let precision = 0.0001
    
    // MARK: Bounds
    
    @Test
    func hexagonTileBounds() {
        
        let tiles: [Hexagon] = [.zero,
                                .init(1, 0, -1)]
        
        let bounds = tiles.bounds(1.0,
                                  .tile)
        
        #expect(bounds.min.x.isEqual(to: -1.0,
                                     withPrecision: precision))
        
        #expect(bounds.min.y.isEqual(to: 0.0,
                                     withPrecision: precision))
        
        #expect(bounds.min.z.isEqual(to: -0.8660254,
                                     withPrecision: precision))
        
        #expect(bounds.max.x.isEqual(to: 2.5,
                                     withPrecision: precision))
        
        #expect(bounds.max.y.isEqual(to: 0.0,
                                     withPrecision: precision))
        
        #expect(bounds.max.z.isEqual(to: 1.7320508,
                                     withPrecision: precision))
    }
    
    @Test
    func hexagonChunkBounds() {
        
        // Chunks on opposite sides of the origin, so the bounds enclose it
        let tiles: [Hexagon] = [.init(5, -3, -2),
                                .init(-5, 3, 2)]
        
        let bounds = tiles.bounds(1.0,
                                  .chunk)
        
        #expect(bounds.min.x.isEqual(to: -32.5,
                                     withPrecision: precision))
        
        #expect(bounds.min.z.isEqual(to: -20.7846097,
                                     withPrecision: precision))
        
        #expect(bounds.max.x.isEqual(to: 32.5,
                                     withPrecision: precision))
        
        #expect(bounds.max.z.isEqual(to: 20.7846097,
                                     withPrecision: precision))
    }
    
    @Test
    func triangleTileBounds() {
        
        let tiles: [Triangle] = [.zero]
        
        let bounds = tiles.bounds(1.0,
                                  .tile)
        
        #expect(bounds.min.x.isEqual(to: -0.8660254,
                                     withPrecision: precision))
        
        #expect(bounds.min.z.isEqual(to: -0.5,
                                     withPrecision: precision))
        
        #expect(bounds.max.x.isEqual(to: 0.8660254,
                                     withPrecision: precision))
        
        #expect(bounds.max.z.isEqual(to: 1.0,
                                     withPrecision: precision))
    }
    
    @Test
    func boundsScaleWithLattice() {
        
        let tiles: [Hexagon] = [.zero,
                                .init(1, 0, -1)]
        
        let bounds = tiles.bounds(2.0,
                                  .tile)
        let expected = tiles.bounds(1.0,
                                    .tile)
        
        #expect(bounds.min.x.isEqual(to: expected.min.x * 2.0,
                                     withPrecision: precision))
        
        #expect(bounds.min.z.isEqual(to: expected.min.z * 2.0,
                                     withPrecision: precision))
        
        #expect(bounds.max.x.isEqual(to: expected.max.x * 2.0,
                                     withPrecision: precision))
        
        #expect(bounds.max.z.isEqual(to: expected.max.z * 2.0,
                                     withPrecision: precision))
    }
    
    // MARK: Unique
    
    @Test
    func uniqueTransposesAndDeduplicates() {
        
        let tiles: [Hexagon] = [.init(14, -3, -11),
                                .init(15, -4, -11),
                                .init(15, -3, -12),
                                .init(14, -3, -11)]
        
        let chunks: Set<Hexagon> = [.init(3, -2, -1),
                                    .init(3, -3, 0),
                                    .init(4, -3, -1)]
        
        #expect(tiles.unique(.tile,
                             .chunk) == chunks)
    }
}
