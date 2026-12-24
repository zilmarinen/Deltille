//
//  HexagonFootprintTests.swift
//
//  Created by Zack Brown on 19/12/2024.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct HexagonFootprintTests {
    
    typealias Footprint = Hexagon.Footprint
    typealias Vertex = Hexagon.Vertex
    
    private let hexagon = Hexagon(1, -2, 1)
    
    private let offsets: [Hexagon] = [.init(0, 0, 0),
                                      .init(1, 0, -1),
                                      .init(2, 0, -2),
                                      .init(1, 1, -2)]
    
    // MARK: Translation
    
    @Test
    func footprintTranslation() {
        
        let footprint = Footprint(hexagon,
                                  offsets)
        
        let tiles: Set<Hexagon> = [.init(2, -2, 0),
                                   .init(3, -2, -1),
                                   .init(2, -1, -1)]
        
        #expect(footprint.tiles == tiles)
    }
    
    // MARK: Rotation
    
    @Test
    func footprintRotation() {
        
        let footprint = Footprint(hexagon,
                                  offsets)
        
        let clockwiseRotation = footprint.rotate(.clockwise)
        let counterClockwiseRotation = footprint.rotate(.counterClockwise)
        
        let clockwiseTiles: Set<Hexagon> = [.init(2, -3, 1),
                                            .init(3, -4, 1),
                                            .init(3, -3, 0)]
        
        let counterClockwiseTiles: Set<Hexagon> = [.init(1, -1, 0),
                                                   .init(1, 0, -1),
                                                   .init(0, 0, 0)]
        
        #expect(clockwiseRotation.tiles == clockwiseTiles)
        #expect(counterClockwiseRotation.tiles == counterClockwiseTiles)
    }
    
    // MARK: Intersection
    
    @Test
    func footprintIntersection() {
        
        let footprint = Footprint(.zero,
                                  [.zero])
        
        let lhs = Footprint(hexagon,
                            offsets)
        
        let rhs = Footprint(.init(2, -2, 0),
                            offsets)
        
        #expect(!footprint.intersects(lhs))
        #expect(!footprint.intersects(rhs))
        #expect(lhs.intersects(rhs))
        #expect(rhs.intersects(lhs))
    }
    
    // MARK: Footprint
    
    @Test
    func footprintIncludesOrigin() {
        
        let footprint = Footprint(hexagon,
                                  offsets)
        
        let tiles: Set<Hexagon> = [.init(1, -2, 1),
                                   .init(2, -2, 0),
                                   .init(3, -2, -1),
                                   .init(2, -1, -1)]
        
        #expect(footprint.footprint == tiles)
    }
    
    // MARK: Perimeter
    
    @Test
    func footprintPerimeter() {
        
        let footprint = Footprint(.zero,
                                  [.init(1, 0, -1)])
        
        let perimeter: Set<Hexagon> = [.init(0, 1, -1),
                                       .init(-1, 1, 0),
                                       .init(-1, 0, 1),
                                       .init(0, -1, 1),
                                       .init(1, -1, 0),
                                       .init(2, 0, -2),
                                       .init(1, 1, -2),
                                       .init(2, -1, -1)]
        
        #expect(Set(footprint.perimeter(1)) == perimeter)
        
        #expect(footprint.perimeter(1).allSatisfy {
            
            !footprint.intersects($0)
        })
    }
    
    // MARK: Unique
    
    @Test
    func footprintUnique() {
        
        let origin = Hexagon(12, -1, -11)
        let chunk = origin.transpose(.tile,
                                     .chunk)
        
        let offsets = chunk.sieve(.chunk).tiles.map {
            
            $0 - origin
        }
        
        let footprint = Footprint(origin,
                                  offsets)
        
        // Every hexagon of the chunk transposes back to the same chunk, origin included
        let chunks: Set<Hexagon> = [chunk]
        
        #expect(footprint.unique(.tile,
                                 .chunk) == chunks)
    }
    
    // MARK: Vertices
    
    @Test
    func footprintVertices() {
        
        let footprint = Footprint(.init(-3, 2, 1),
                                  [.init(0, 0, 0),
                                   .init(1, 0, -1)])
        
        let vertices: Set<Vertex> = [.init(-2, 2, 1),
                                     .init(-3, 2, 0),
                                     .init(-3, 3, 1),
                                     .init(-4, 2, 1),
                                     .init(-3, 2, 2),
                                     .init(-3, 1, 1),
                                     .init(-1, 2, 0),
                                     .init(-2, 2, -1),
                                     .init(-2, 3, 0),
                                     .init(-2, 1, 0)]
        
        #expect(Set(footprint.vertices(.tile)) == vertices)
    }
}
