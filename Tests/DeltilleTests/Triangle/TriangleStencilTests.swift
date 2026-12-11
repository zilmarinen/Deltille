//
//  TriangleStencilTests.swift
//
//  Created by Zack Brown on 11/12/2026.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct TriangleStencilTests {
    
    typealias Stencil = Triangle.Stencil
    
    private let triangle = Triangle(0, 1, -1)
    
    private let vertices: [Stencil.Vertex] = Stencil.Vertex.allCases
    
    // MARK: Corners
    
    @Test
    func tileStencilCorners() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.v0.isEqual(to: triangle.vertex(.c0,
                                                       .tile).vector(1.0)))
        
        #expect(stencil.v1.isEqual(to: triangle.vertex(.c1,
                                                       .tile).vector(1.0)))
        
        #expect(stencil.v2.isEqual(to: triangle.vertex(.c2,
                                                       .tile).vector(1.0)))
    }
    
    @Test
    func chunkStencilCorners() {
        
        let stencil = triangle.stencil(.chunk)
        
        #expect(stencil.v0.isEqual(to: triangle.vertex(.c0,
                                                       .chunk).vector(1.0)))
        
        #expect(stencil.v1.isEqual(to: triangle.vertex(.c1,
                                                       .chunk).vector(1.0)))
        
        #expect(stencil.v2.isEqual(to: triangle.vertex(.c2,
                                                       .chunk).vector(1.0)))
    }
    
    // MARK: Midpoints
    
    @Test
    func stencilEdgeMidpoints() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.v5.isEqual(to: stencil.v0.mid(stencil.v1)))
        
        #expect(stencil.v7.isEqual(to: stencil.v0.mid(stencil.v2)))
        
        #expect(stencil.v13.isEqual(to: stencil.v1.mid(stencil.v2)))
    }
    
    // MARK: Inner Subdivision
    
    @Test
    func stencilInnerSubdivision() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.v6.isEqual(to: stencil.v5.mid(stencil.v7)))
        
        #expect(stencil.v9.isEqual(to: stencil.v5.mid(stencil.v13)))
        
        #expect(stencil.v10.isEqual(to: stencil.v7.mid(stencil.v13)))
    }
    
    // MARK: Outer Subdivision
    
    @Test
    func stencilOuterSubdivision() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.v3.isEqual(to: stencil.v0.mid(stencil.v5)))
        
        #expect(stencil.v4.isEqual(to: stencil.v0.mid(stencil.v7)))
        
        #expect(stencil.v8.isEqual(to: stencil.v1.mid(stencil.v5)))
        
        #expect(stencil.v11.isEqual(to: stencil.v2.mid(stencil.v7)))
        
        #expect(stencil.v12.isEqual(to: stencil.v1.mid(stencil.v13)))
        
        #expect(stencil.v14.isEqual(to: stencil.v2.mid(stencil.v13)))
    }
    
    // MARK: Center
    
    @Test
    func stencilCenter() {
        
        let stencil = triangle.stencil(.tile)
        
        let expected = triangle.corners.map {
            
            triangle.vertex($0,
                            .tile).vector(1.0)
        }.reduce(Vector.zero,
                 +) / 3.0
        
        #expect(stencil.center.isEqual(to: expected))
    }
    
    // MARK: Perimeter
    
    @Test
    func stencilPerimeter() {
        
        let stencil = triangle.stencil(.tile)
        
        let expected: [Vector] = [stencil.v0,
                                  stencil.v1,
                                  stencil.v2]
        
        #expect(stencil.perimeter == expected)
    }
    
    // MARK: Divisions
    
    @Test
    func stencilDivisions() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.division(.d0) == [.v0,
                                          .v3,
                                          .v4])
        
        #expect(stencil.division(.d1) == [.v3,
                                          .v6,
                                          .v4])
        
        #expect(stencil.division(.d2) == [.v3,
                                          .v5,
                                          .v6])
        
        #expect(stencil.division(.d3) == [.v5,
                                          .v9,
                                          .v6])
        
        #expect(stencil.division(.d4) == [.v5,
                                          .v8,
                                          .v9])
        
        #expect(stencil.division(.d5) == [.v8,
                                          .v12,
                                          .v9])
        
        #expect(stencil.division(.d6) == [.v8,
                                          .v1,
                                          .v12])
        
        #expect(stencil.division(.d7) == [.v4,
                                          .v6,
                                          .v7])
        
        #expect(stencil.division(.d8) == [.v6,
                                          .v10,
                                          .v7])
        
        #expect(stencil.division(.d9) == [.v6,
                                          .v9,
                                          .v10])
        
        #expect(stencil.division(.d10) == [.v9,
                                           .v13,
                                           .v10])
        
        #expect(stencil.division(.d11) == [.v9,
                                           .v12,
                                           .v13])
        
        #expect(stencil.division(.d12) == [.v7,
                                           .v10,
                                           .v11])
        
        #expect(stencil.division(.d13) == [.v10,
                                           .v14,
                                           .v11])
        
        #expect(stencil.division(.d14) == [.v10,
                                           .v13,
                                           .v14])
        
        #expect(stencil.division(.d15) == [.v11,
                                           .v14,
                                           .v2])
    }
    
    // MARK: Vertex Lookup
    
    @Test
    func stencilVertexLookup() {
        
        let stencil = triangle.stencil(.tile)
        
        #expect(stencil.vertex(.v0) == stencil.v0)
        
        #expect(stencil.vertex(.v13) == stencil.v13)
        
        #expect(stencil.vertex(.center) == stencil.center)
    }
    
    // MARK: Lattice
    
    @Test
    func stencilScalesWithLattice() {
        
        let stencil = triangle.stencil(.tile,
                                       2.0)
        let expected = triangle.stencil(.tile)
        
        for vertex in vertices {
            
            #expect(stencil.vertex(vertex).isEqual(to: expected.vertex(vertex) * 2.0))
        }
    }
}
