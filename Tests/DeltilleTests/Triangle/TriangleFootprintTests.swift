//
//  TriangleFootprintTests.swift
//
//  Created by Zack Brown on 25/05/2024.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct TriangleFootprintTests {
    
    typealias Footprint = Triangle.Footprint
    typealias Vertex = Triangle.Vertex
    
    private let pointyTriangle = Triangle(1, -2, 1)
    private let flatTriangle = Triangle(2, -1, -2)
    
    private let offsets: [Triangle] = [.init(0, 0, 0),
                                       .init(0, 0, -1),
                                       .init(1, 0, -1),
                                       .init(1, 0, -2),
                                       .init(1, 1, -2),
                                       .init(1, 1, -3),
                                       .init(2, 1, -3)]
    
    // MARK: Translation
    
    @Test
    func footprintTranslationPointy() {
        
        let footprint = Footprint(pointyTriangle,
                                  offsets)
        
        let tiles: Set<Triangle> = [.init(1, -2, 0),
                                    .init(2, -2, 0),
                                    .init(2, -2, -1),
                                    .init(2, -1, -1),
                                    .init(2, -1, -2),
                                    .init(3, -1, -2)]
        
        #expect(footprint.tiles == tiles)
    }
    
    @Test
    func footprintTranslationFlat() {
        
        let footprint = Footprint(flatTriangle,
                                  offsets)
        
        let tiles: Set<Triangle> = [.init(2, -1, -1),
                                    .init(1, -1, -1),
                                    .init(1, -1, 0),
                                    .init(1, -2, 0),
                                    .init(1, -2, 1),
                                    .init(0, -2, 1)]
        
        #expect(footprint.tiles == tiles)
    }
    
    // MARK: Rotation
    
    @Test
    func footprintRotationPointy() {
        
        let footprint = Footprint(pointyTriangle,
                                  offsets)
        
        let clockwiseRotation = footprint.rotate(.clockwise)
        let counterClockwiseRotation = footprint.rotate(.counterClockwise)
        
        let clockwiseTiles: Set<Triangle> = [.init(1, -3, 1),
                                             .init(1, -3, 2),
                                             .init(1, -4, 2),
                                             .init(2, -4, 2),
                                             .init(2, -5, 2),
                                             .init(2, -5, 3)]
        
        let counterClockwiseTiles: Set<Triangle> = [.init(0, -2, 1),
                                                    .init(0, -1, 1),
                                                    .init(-1, -1, 1),
                                                    .init(-1, -1, 2),
                                                    .init(-2, -1, 2),
                                                    .init(-2, 0, 2)]
        
        #expect(clockwiseRotation.tiles == clockwiseTiles)
        #expect(counterClockwiseRotation.tiles == counterClockwiseTiles)
    }
    
    @Test
    func footprintRotationFlat() {
        
        let footprint = Footprint(flatTriangle,
                                  offsets)
        
        let clockwiseRotation = footprint.rotate(.clockwise)
        let counterClockwiseRotation = footprint.rotate(.counterClockwise)
        
        let clockwiseTiles: Set<Triangle> = [.init(2, 0, -2),
                                             .init(2, 0, -3),
                                             .init(2, 1, -3),
                                             .init(1, 1, -3),
                                             .init(1, 2, -3),
                                             .init(1, 2, -4)]
        
        let counterClockwiseTiles: Set<Triangle> = [.init(3, -1, -2),
                                                    .init(3, -2, -2),
                                                    .init(4, -2, -2),
                                                    .init(4, -2, -3),
                                                    .init(5, -2, -3),
                                                    .init(5, -3, -3)]
        
        #expect(clockwiseRotation.tiles == clockwiseTiles)
        #expect(counterClockwiseRotation.tiles == counterClockwiseTiles)
    }
    
    // MARK: Intersection
    
    @Test
    func footprintIntersection() {
        
        let footprint = Footprint(.zero,
                                  [.zero])
        
        let lhs = Footprint(pointyTriangle,
                            offsets)
        
        let rhs = Footprint(flatTriangle,
                            offsets)
        
        #expect(!footprint.intersects(lhs))
        #expect(!footprint.intersects(rhs))
        #expect(lhs.intersects(rhs))
        #expect(rhs.intersects(lhs))
    }
    
    // MARK: Footprint
    
    @Test
    func footprintIncludesOrigin() {
        
        let footprint = Footprint(pointyTriangle,
                                  offsets)
        
        let tiles: Set<Triangle> = [.init(1, -2, 1),
                                    .init(1, -2, 0),
                                    .init(2, -2, 0),
                                    .init(2, -2, -1),
                                    .init(2, -1, -1),
                                    .init(2, -1, -2),
                                    .init(3, -1, -2)]
        
        #expect(footprint.footprint == tiles)
    }
    
    // MARK: Perimeter
    
    @Test
    func footprintPerimeter() {
        
        let footprint = Footprint(.zero,
                                  [.init(-1, 0, 0)])
        
        let perimeter: Set<Triangle> = [.init(0, -1, 0),
                                        .init(0, 0, -1),
                                        .init(-1, 1, 0),
                                        .init(-1, 0, 1)]
        
        #expect(Set(footprint.perimeter(1)) == perimeter)
        
        #expect(footprint.perimeter(1).allSatisfy {
            
            !footprint.intersects($0)
        })
    }
    
    // MARK: Unique
    
    @Test
    func footprintUnique() {
        
        // The centre tile of a pointy chunk, so every sieve tile maps back to the same chunk
        let origin = Triangle(4, 0, -4)
        let chunk = origin.transpose(.tile,
                                     .chunk)
        
        let offsets = chunk.sieve(.chunk).tiles.map {
            
            $0 - origin
        }
        
        let footprint = Footprint(origin,
                                  offsets)
        
        // Every triangle of the chunk transposes back to the same chunk, origin included
        let chunks: Set<Triangle> = [chunk]
        
        #expect(footprint.unique(.tile,
                                 .chunk) == chunks)
    }
    
    // MARK: Vertices
    
    @Test
    func footprintVertices() {
        
        let footprint = Footprint(.zero,
                                  [.init(0, 0, 0),
                                   .init(-1, 0, 0)])
        
        // The two tiles share an edge, so the union has four vertices
        let vertices: Set<Vertex> = [.init(1, 0, 0),
                                     .init(0, 1, 0),
                                     .init(0, 0, 1),
                                     .init(-1, 1, 1)]
        
        #expect(Set(footprint.vertices(.tile)) == vertices)
    }
}
