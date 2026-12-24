//
//  HexagonStencilTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct HexagonStencilTests {
    
    typealias Stencil = Hexagon.Stencil
    
    private let hexagon = Hexagon(3, -2, -1)
    
    private let corners: [Hexagon.Corner] = [.c0,
                                             .c1,
                                             .c2,
                                             .c3,
                                             .c4,
                                             .c5]
    
    private let vertices: [Stencil.Vertex] = [.v0,
                                              .v1,
                                              .v2,
                                              .v3,
                                              .v4,
                                              .v5]
    
    // MARK: Corners
    
    @Test
    func tileStencilCorners() {
        
        let stencil = hexagon.stencil(.tile)
        
        for (corner, vertex) in zip(corners,
                                    vertices) {
            
            let expected = hexagon.vertex(corner,
                                          .tile).vector(1.0)
            
            #expect(stencil.vertex(vertex).isEqual(to: expected))
        }
    }
    
    @Test
    func chunkStencilCorners() {
        
        let stencil = hexagon.stencil(.chunk)
        
        for (corner, vertex) in zip(corners,
                                    vertices) {
            
            let expected = hexagon.vertex(corner,
                                          .chunk).vector(1.0)
            
            #expect(stencil.vertex(vertex).isEqual(to: expected))
        }
    }
    
    // MARK: Center
    
    @Test
    func stencilCenter() {
        
        let stencil = hexagon.stencil(.tile)
        
        let expected = hexagon.corners.map {
            
            hexagon.vertex($0,
                           .tile).vector(1.0)
        }.reduce(Vector.zero,
                 +) / 6.0
        
        #expect(stencil.center.isEqual(to: expected))
    }
    
    // MARK: Perimeter
    
    @Test
    func stencilPerimeter() {
        
        let stencil = hexagon.stencil(.tile)
        
        let expected: [Vector] = [stencil.v0,
                                  stencil.v1,
                                  stencil.v2,
                                  stencil.v3,
                                  stencil.v4,
                                  stencil.v5]
        
        #expect(stencil.perimeter == expected)
    }
    
    // MARK: Divisions
    
    @Test
    func stencilDivisions() {
        
        let stencil = hexagon.stencil(.tile)
        
        #expect(stencil.division(.d0) == [.center,
                                          .v0,
                                          .v6])
        
        #expect(stencil.division(.d1) == [.center,
                                          .v6,
                                          .v1])
        
        #expect(stencil.division(.d2) == [.center,
                                          .v1,
                                          .v7])
        
        #expect(stencil.division(.d3) == [.center,
                                          .v7,
                                          .v2])
        
        #expect(stencil.division(.d4) == [.center,
                                          .v2,
                                          .v8])
        
        #expect(stencil.division(.d5) == [.center,
                                          .v8,
                                          .v3])
        
        #expect(stencil.division(.d6) == [.center,
                                          .v3,
                                          .v9])
        
        #expect(stencil.division(.d7) == [.center,
                                          .v9,
                                          .v4])
        
        #expect(stencil.division(.d8) == [.center,
                                          .v4,
                                          .v10])
        
        #expect(stencil.division(.d9) == [.center,
                                          .v10,
                                          .v5])
        
        #expect(stencil.division(.d10) == [.center,
                                           .v5,
                                           .v11])
        
        #expect(stencil.division(.d11) == [.center,
                                           .v11,
                                           .v0])
    }
    
    // MARK: Vertex Lookup
    
    @Test
    func stencilVertexLookup() {
        
        let stencil = hexagon.stencil(.tile)
        
        #expect(stencil.vertex(.v0) == stencil.v0)
        
        #expect(stencil.vertex(.v3) == stencil.v3)
        
        #expect(stencil.vertex(.center) == stencil.center)
    }
    
    // MARK: Lattice
    
    @Test
    func stencilScalesWithLattice() {
        
        let stencil = hexagon.stencil(.tile,
                                      2.0)
        let expected = hexagon.stencil(.tile)
        
        for vertex in vertices {
            
            #expect(stencil.vertex(vertex).isEqual(to: expected.vertex(vertex) * 2.0))
        }
    }
}
