//
//  TriangleTests.swift
//
//  Created by Zack Brown on 25/05/2024.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct TriangleTests {
    
    typealias Vertex = Triangle.Vertex
    
    // MARK: Edges
    
    @Test
    func edgesShareVerticesWithNeighbours() {
        
        let triangle = Triangle.zero
        
        for edge in triangle.edges {
            
            let adjacent = triangle.neighbour(edge)
            
            let vertices = Set(edge.corners.map {
                
                triangle.vertex($0)
            })
            
            #expect(vertices.isSubset(of: adjacent.vertices()))
        }
    }
    
    // MARK: Corners / Edges
    
    @Test
    func cornerIDs() {
        
        #expect(Triangle.Corner.c0.id == "0")
        #expect(Triangle.Corner.c1.id == "1")
        #expect(Triangle.Corner.c2.id == "2")
    }
    
    @Test
    func cornerCorners() {
        
        #expect(Triangle.Corner.c0.corners == [.c1, .c2])
        #expect(Triangle.Corner.c1.corners == [.c2, .c0])
        #expect(Triangle.Corner.c2.corners == [.c0, .c1])
    }
    
    @Test
    func cornerEdges() {
        
        #expect(Triangle.Corner.c0.edges == [.e0, .e2])
        #expect(Triangle.Corner.c1.edges == [.e1, .e0])
        #expect(Triangle.Corner.c2.edges == [.e2, .e1])
    }
    
    @Test
    func edgeIDs() {
        
        #expect(Triangle.Edge.e0.id == "0")
        #expect(Triangle.Edge.e1.id == "1")
        #expect(Triangle.Edge.e2.id == "2")
    }
    
    @Test
    func edgeCorners() {
        
        #expect(Triangle.Edge.e0.corners == [.c2, .c1])
        #expect(Triangle.Edge.e1.corners == [.c0, .c2])
        #expect(Triangle.Edge.e2.corners == [.c1, .c0])
    }
    
    @Test
    func edgeEdges() {
        
        #expect(Triangle.Edge.e0.edges == [.e1, .e2])
        #expect(Triangle.Edge.e1.edges == [.e2, .e0])
        #expect(Triangle.Edge.e2.edges == [.e0, .e1])
    }
    
    // MARK: Distance
    
    @Test
    func distance() {
        
        let lhs = Triangle(-3, 2, 0)
        let rhs = Triangle(2, -1, 2)
        
        #expect(lhs.distance(lhs) == 0)
        #expect(rhs.distance(rhs) == 0)
        #expect(lhs.distance(.zero) == 5)
        #expect(lhs.distance(rhs) == 10)
    }
    
    @Test
    func disc() {
        
        let triangle = Triangle.zero
        
        #expect(triangle.disc(0).count == 1)
        #expect(triangle.disc(1).count == 4)
        #expect(triangle.disc(2).count == 10)
        #expect(triangle.disc(3).count == 19)
    }
    
    // MARK: Contains Vector
    
    @Test
    func triangleTileContainsVector() {
        
        let scale = Scale.tile
        let triangle = Triangle(-6, 11, -6)
        let center = triangle.vertex.vector()
        let neighbour = triangle.neighbour(.e0)
        let outside = neighbour.vertex.vector()
        
        #expect(triangle.contains(center,
                                  scale))
        
        #expect(!triangle.contains(.zero,
                                   scale))
        
        #expect(!triangle.contains(outside,
                                   scale))
        
        for corner in triangle.corners {
            
            let vertex = triangle.vertex(corner,
                                         scale)
            
            #expect(triangle.contains(vertex.vector(),
                                      scale))
        }
    }
    
    @Test
    func triangleChunkContainsVector() {
        
        let scale = Scale.chunk
        let triangle = Triangle(-2, 3, -2)
        let center = triangle.transpose(scale,
                                        .tile).vertex.vector()
        let neighbour = triangle.neighbour(.e0)
        let outside = neighbour.transpose(scale,
                                          .tile).vertex.vector()
        
        #expect(triangle.contains(center,
                                  scale))
        
        #expect(!triangle.contains(.zero,
                                   scale))
        
        #expect(!triangle.contains(outside,
                                   scale))
        
        for corner in triangle.corners {
            
            let vertex = triangle.vertex(corner,
                                         scale)
            
            #expect(triangle.contains(vertex.vector(),
                                      scale))
        }
    }
    
    @Test
    func triangleRegionContainsVector() {
        
        let scale = Scale.region
        let triangle = Triangle(-1, 1, -1)
        let center = triangle.transpose(scale,
                                        .tile).vertex.vector()
        let neighbour = triangle.neighbour(.e0)
        let outside = neighbour.transpose(scale,
                                          .tile).vertex.vector()
        
        #expect(triangle.contains(center,
                                  scale))
        
        #expect(!triangle.contains(.zero,
                                   scale))
        
        #expect(!triangle.contains(outside,
                                   scale))
        
        for corner in triangle.corners {
            
            let vertex = triangle.vertex(corner,
                                         scale)
            
            #expect(triangle.contains(vertex.vector(),
                                      scale))
        }
    }
    
    @Test
    func vectorRoundTrip() {
        
        // A world-space vector just inside a corner converts back to the same tile.
        let t = 0.9999
        
        let triangle0 = Triangle(0, 1, -1)
        let vector0 = triangle0.vertex.vector().lerp(triangle0.vertex(.c2).vector(),
                                                     t)
        
        let triangle1 = Triangle(-1, 0, 0)
        let vector1 = triangle1.vertex.vector().lerp(triangle1.vertex(.c1).vector(),
                                                     t)
        
        #expect(Triangle(vector0) == triangle0)
        
        #expect(Triangle(vector1) == triangle1)
    }
    
    @Test
    func closestTileVertex() {
        
        let scale = Scale.tile
        let tile = Triangle(-3, 2, 1)
        
        let center = tile.vertex.vector()
        let vertex = tile.vertex(.c0,
                                 scale)
        
        let vector = center.mid(vertex.vector())
        
        #expect(tile.closest(vertex: vector,
                             scale) == vertex)
    }
    
    @Test
    func closestChunkVertex() {
        
        let scale = Scale.chunk
        let tile = Triangle(-3, 2, 1)
        
        let center = tile.transpose(scale,
                                    .tile).vertex.vector()
        let vertex = tile.vertex(.c0,
                                 scale)
        
        let vector = center.mid(vertex.vector())
        
        #expect(tile.closest(vertex: vector,
                             scale) == vertex)
    }
    
    @Test
    func closestRegionVertex() {
        
        let scale = Scale.region
        let tile = Triangle(-3, 2, 1)
        
        let center = tile.transpose(scale,
                                    .tile).vertex.vector()
        let vertex = tile.vertex(.c0,
                                 scale)
        
        let vector = center.mid(vertex.vector())
        
        #expect(tile.closest(vertex: vector,
                             scale) == vertex)
    }
    
    // MARK: Center
    
    @Test
    func tileCenter() {
        
        let triangle = Triangle(0, 1, -1)
        
        let center = triangle.center(.tile)
        
        #expect(center.x.isEqual(to: 1.7320508,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func chunkCenter() {
        
        let chunk = Triangle(-2, 2, -1)
        
        let center = chunk.center(.chunk)
        
        // the centre is relative to the centre of the parent region
        #expect(center.x.isEqual(to: 10.3923048,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: 6.0,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func regionCenter() {
        
        let region = Triangle(-1, 0, 0)
        
        let center = region.center(.region)
        
        #expect(center.x.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: -16.0,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func chunkCenterIsRelative() {
        
        let chunk = Triangle(-2, 2, -1)
        let region = chunk.transpose(.chunk,
                                     .region)
        
        let center = chunk.center(.chunk) + region.center(.region)
        let absolute = chunk.transpose(.chunk,
                                       .tile).vertex.vector()
        
        #expect(center.x.isEqual(to: absolute.x,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: absolute.z,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func centerScalesWithLattice() {
        
        let chunk = Triangle(-2, 2, -1)
        
        let center = chunk.center(.chunk, 2.0)
        let expected = chunk.center(.chunk) * 2.0
        
        #expect(center.x.isEqual(to: expected.x,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: expected.y,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: expected.z,
                                 withPrecision: 0.0001))
    }
    
    // MARK: Pointy / Flat
    
    @Test
    func unitTriangleIsPointy() {
        
        let lhs = Triangle.zero
        let rhs = Triangle(-11, 5, 5)
        
        #expect(lhs.isPointy)
        #expect(!rhs.isPointy)
    }
    
    @Test
    func orientation() {
        
        let pointy = Triangle(0, 1, -1)
        let flat = Triangle(0, 0, -1)
        
        #expect(pointy.orientation.isEqual(to: 0.0,
                                           withPrecision: 0.0001))
        
        #expect(flat.orientation.isEqual(to: .pi,
                                         withPrecision: 0.0001))
    }
    
    // MARK: Neighbours
    
    @Test
    func pointyNeighboursAdjacency() {
        
        let triangle = Triangle(-11, 5, 5)
        
        let tiles: OrderedSet<Triangle> = [.init(-10, 5, 5),
                                           .init(-11, 6, 5),
                                           .init(-11, 5, 6)]
        
        let neighbours = OrderedSet(triangle.edges.map {
            
            triangle.neighbour($0)
        })
        
        #expect(neighbours == tiles)
        
        #expect(triangle.adjacent == tiles)
    }
    
    @Test
    func flatNeighboursAdjacency() {
        
        let triangle = Triangle(16, -16, 0)
        
        let tiles: OrderedSet<Triangle> = [.init(15, -16, 0),
                                           .init(16, -17, 0),
                                           .init(16, -16, -1)]
        
        let neighbours = OrderedSet(triangle.edges.map {
            
            triangle.neighbour($0)
        })
        
        #expect(neighbours == tiles)
        
        #expect(triangle.adjacent == tiles)
    }
    
    // MARK: Vertices / Corners
    
    @Test
    func pointyVerticesAndCorners() {
        
        let triangle = Triangle(-5, 10, -5)
        
        let vertices: OrderedSet<Vertex> = [.init(-4, 10, -5),
                                            .init(-5, 11, -5),
                                            .init(-5, 10, -4)]
        
        let triangleCorners = OrderedSet(vertices.map {
            
            triangle.corner($0,
                            .tile)!
        })
        
        let triangleVertices = OrderedSet(triangle.corners.map {
            
            triangle.vertex($0,
                            .tile)
        })
        
        #expect(triangle.isPointy)
        
        #expect(triangleCorners == triangle.corners)
        
        #expect(triangleVertices == vertices)
        
        #expect(triangleVertices == triangle.vertices(.tile))
        
        #expect(triangle.corner(.zero) == nil)
    }
    
    @Test
    func flatVerticesAndCorners() {
        
        let triangle = Triangle(-13, 8, 4)
        
        let vertices: OrderedSet<Vertex> = [.init(-13, 9, 5),
                                            .init(-12, 8, 5),
                                            .init(-12, 9, 4)]
        
        let triangleCorners = OrderedSet(vertices.map {
            
            triangle.corner($0,
                            .tile)!
        })
        
        let triangleVertices = OrderedSet(triangle.corners.map {
            
            triangle.vertex($0,
                            .tile)
        })
        
        #expect(!triangle.isPointy)
        
        #expect(triangleCorners == triangle.corners)
        
        #expect(triangleVertices == vertices)
        
        #expect(triangleVertices == triangle.vertices(.tile))
        
        #expect(triangle.corner(.zero) == nil)
    }
    
    @Test
    func pointyChunkVertices() {
        
        let triangle = Triangle(-4, 4, 0)
        
        let vertices: OrderedSet<Vertex> = [.init(-13, 15, -1),
                                            .init(-17, 19, -1),
                                            .init(-17, 15, 3)]
        
        let triangleVertices = OrderedSet(triangle.corners.map {
            
            triangle.vertex($0,
                            .chunk)
        })
        
        #expect(triangle.isPointy)
        
        #expect(triangleVertices == vertices)
        
        #expect(triangleVertices == triangle.vertices(.chunk))
    }
    
    @Test
    func flatRegionVertices() {
        
        let triangle = Triangle(1, -1, -1)
        
        let vertices: OrderedSet<Vertex> = [.init(11, -5, -5),
                                            .init(27, -21, -5),
                                            .init(27, -5, -21)]
        
        let triangleVertices = OrderedSet(triangle.corners.map {
            
            triangle.vertex($0,
                            .region)
        })
        
        #expect(!triangle.isPointy)
        
        #expect(triangleVertices == vertices)
        
        #expect(triangleVertices == triangle.vertices(.region))
    }
    
    // MARK: Size
    
    @Test
    func sizeForScale() {
        
        #expect(Triangle.size(for: .tile) == 1)
        
        #expect(Triangle.size(for: .chunk) == 7)
        
        #expect(Triangle.size(for: .region) == 31)
    }
    
    // MARK: Child / Parent
    
    @Test
    func childParentRoundTrip() {
        
        // The parent of the centre tile of each chunk is the chunk itself
        let chunks: Set<Triangle> = [.init(-2, 2, -1),
                                     .init(-2, 3, -1),
                                     .init(-2, 3, -2),
                                     .init(-1, 3, -2),
                                     .init(-1, 2, -2),
                                     .init(-1, 2, -1)]
        
        for chunk in chunks {
            
            #expect(chunk.child(4).parent(4) == chunk)
        }
    }
    
    // MARK: Transposing
    
    @Test
    func transposeRegionToTile() {
        
        let regions: Set<Triangle> = [.init(-1, 0, 0),
                                      .init(-1, 1, 0),
                                      .init(-1, 1, -1),
                                      .init(0, 1, -1),
                                      .init(0, 0, -1),
                                      .zero]
        
        let transposed = regions.transpose(.region,
                                           .tile)
        
        // The centre tile of each region
        let tiles: Set<Triangle> = [.init(-11, 5, 5),
                                    .init(-16, 16, 0),
                                    .init(-11, 21, -11),
                                    .init(0, 16, -16),
                                    .init(5, 5, -11),
                                    .zero]
        
        #expect(transposed == tiles)
    }
    
    @Test
    func transposeRegionToChunk() {
        
        let regions: Set<Triangle> = [.init(-1, 0, 0),
                                      .init(-1, 1, 0),
                                      .init(-1, 1, -1),
                                      .init(0, 1, -1),
                                      .init(0, 0, -1),
                                      .zero]
        
        let transposed = regions.transpose(.region,
                                           .chunk)
        
        // The centre chunk of each region
        let chunks: Set<Triangle> = [.init(-3, 1, 1),
                                     .init(-4, 4, 0),
                                     .init(-3, 5, -3),
                                     .init(0, 4, -4),
                                     .init(1, 1, -3),
                                     .zero]
        
        #expect(transposed == chunks)
    }
    
    @Test
    func transposeChunkToRegion() {
        
        let chunks: Set<Triangle> = [.init(-2, 2, -1),
                                     .init(-2, 3, -1),
                                     .init(-2, 3, -2),
                                     .init(-1, 3, -2),
                                     .init(-1, 2, -2),
                                     .init(-1, 2, -1)]
        
        let transposed = chunks.transpose(.chunk,
                                          .region)
        
        // The parent region of each chunk
        let regions: Set<Triangle> = [.init(-1, 0, 0),
                                      .init(-1, 1, 0),
                                      .init(-1, 1, -1),
                                      .init(0, 1, -1),
                                      .init(0, 0, -1),
                                      .zero]
        
        #expect(transposed == regions)
    }
    
    @Test
    func transposeChunkToTile() {
        
        let chunks: Set<Triangle> = [.init(-2, 2, -1),
                                     .init(-2, 3, -1),
                                     .init(-2, 3, -2),
                                     .init(-1, 3, -2),
                                     .init(-1, 2, -2),
                                     .init(-1, 2, -1)]
        
        let transposed = chunks.transpose(.chunk,
                                          .tile)
        
        // The centre tile of each chunk
        let tiles: Set<Triangle> = [.init(-7, 9, -3),
                                    .init(-8, 12, -4),
                                    .init(-7, 13, -7),
                                    .init(-4, 12, -8),
                                    .init(-3, 9, -7),
                                    .init(-4, 8, -4)]
        
        #expect(transposed == tiles)
    }
    
    @Test
    func transposeTileToChunk() {
        
        let tiles: Set<Triangle> = [.init(-6, 10, -5),
                                    .init(-6, 11, -5),
                                    .init(-6, 11, -6),
                                    .init(-5, 11, -6),
                                    .init(-5, 10, -6),
                                    .init(-5, 10, -5)]
        
        let transposed = tiles.transpose(.tile,
                                         .chunk)
        
        // The parent chunk of each tile
        let chunks: Set<Triangle> = [.init(-2, 2, -1),
                                     .init(-2, 3, -1),
                                     .init(-2, 3, -2),
                                     .init(-1, 3, -2),
                                     .init(-1, 2, -2),
                                     .init(-1, 2, -1)]
        
        #expect(transposed == chunks)
    }
    
    @Test
    func transposeTileToRegion() {
        
        let tiles: Set<Triangle> = [.init(-6, 10, -5),
                                    .init(-6, 11, -5),
                                    .init(-6, 11, -6),
                                    .init(-5, 11, -6),
                                    .init(-5, 10, -6),
                                    .init(-5, 10, -5)]
        
        let transposed = tiles.transpose(.tile,
                                         .region)
        
        // The parent region of each tile
        let regions: Set<Triangle> = [.init(-1, 0, 0),
                                      .init(-1, 1, 0),
                                      .init(-1, 1, -1),
                                      .init(0, 1, -1),
                                      .init(0, 0, -1),
                                      .zero]
        
        #expect(transposed == regions)
    }
    
    // MARK: Sieve
    
    @Test
    func pointyTileSieve() {
        
        let triangle = Triangle(2, -1, -1)
        let sieve = triangle.sieve(.tile)
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .tile)
        #expect(sieve.tiles.count == 1)
        #expect(sieve.vertices.count == 3)
        #expect(sieve.tiles.contains(triangle))
        #expect(sieve.vertices.isSuperset(of: triangle.vertices(.tile)))
    }
    
    @Test
    func flatTileSieve() {
        
        let triangle = Triangle(-1, -1, 1)
        let sieve = triangle.sieve(.tile)
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .tile)
        #expect(sieve.tiles.count == 1)
        #expect(sieve.vertices.count == 3)
        #expect(sieve.tiles.contains(triangle))
        #expect(sieve.vertices.isSuperset(of: triangle.vertices(.tile)))
    }
    
    @Test
    func pointyChunkSieve() {
        
        let triangle = Triangle(2, -1, -1)
        let sieve = triangle.sieve(.chunk)
        let tile = triangle.transpose(.chunk,
                                      .tile)
        
        let tiles: Set<Triangle> = [.init(7, -5, -2),
                                    .init(7, -5, -3),
                                    .init(7, -4, -3),
                                    .init(7, -4, -4),
                                    .init(7, -3, -4),
                                    .init(7, -3, -5),
                                    .init(7, -2, -5),
                                    .init(8, -5, -3),
                                    .init(8, -5, -4),
                                    .init(8, -4, -4),
                                    .init(8, -4, -5),
                                    .init(8, -3, -5),
                                    .init(9, -5, -4),
                                    .init(9, -5, -5),
                                    .init(9, -4, -5),
                                    .init(10, -5, -5)]
        
        let vertices: Set<Triangle.Vertex> = [.init(7, -5, -1),
                                              .init(7, -4, -2),
                                              .init(7, -3, -3),
                                              .init(7, -2, -4),
                                              .init(7, -1, -5),
                                              .init(8, -5, -2),
                                              .init(8, -4, -3),
                                              .init(8, -3, -4),
                                              .init(8, -2, -5),
                                              .init(9, -5, -3),
                                              .init(9, -4, -4),
                                              .init(9, -3, -5),
                                              .init(10, -5, -4),
                                              .init(10, -4, -5),
                                              .init(11, -5, -5)]
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .chunk)
        #expect(sieve.tiles.count == tiles.count)
        #expect(sieve.vertices.count == vertices.count)
        #expect(sieve.tiles.contains(tile))
        #expect(sieve.tiles.isSuperset(of: tiles))
        #expect(sieve.vertices.isSuperset(of: vertices))
    }
    
    @Test
    func flatChunkSieve() {
        
        let triangle = Triangle(-1, -1, 1)
        let sieve = triangle.sieve(.chunk)
        let tile = triangle.transpose(.chunk,
                                      .tile)
        
        let tiles: Set<Triangle> = [.init(-2, -5, 6),
                                    .init(-2, -4, 6),
                                    .init(-2, -4, 5),
                                    .init(-2, -3, 5),
                                    .init(-2, -3, 4),
                                    .init(-2, -2, 4),
                                    .init(-2, -2, 3),
                                    .init(-3, -4, 6),
                                    .init(-3, -3, 6),
                                    .init(-3, -3, 5),
                                    .init(-3, -2, 5),
                                    .init(-3, -2, 4),
                                    .init(-4, -3, 6),
                                    .init(-4, -2, 6),
                                    .init(-4, -2, 5),
                                    .init(-5, -2, 6)]
        
        let vertices: Set<Triangle.Vertex> = [.init(-1, -5, 7),
                                              .init(-1, -4, 6),
                                              .init(-1, -3, 5),
                                              .init(-1, -2, 4),
                                              .init(-1, -1, 3),
                                              .init(-2, -4, 7),
                                              .init(-2, -3, 6),
                                              .init(-2, -2, 5),
                                              .init(-2, -1, 4),
                                              .init(-3, -3, 7),
                                              .init(-3, -2, 6),
                                              .init(-3, -1, 5),
                                              .init(-4, -2, 7),
                                              .init(-4, -1, 6),
                                              .init(-5, -1, 7)]
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .chunk)
        #expect(sieve.tiles.count == tiles.count)
        #expect(sieve.vertices.count == vertices.count)
        #expect(sieve.tiles.contains(tile))
        #expect(sieve.tiles.isSuperset(of: tiles))
        #expect(sieve.vertices.isSuperset(of: vertices))
    }
    
    @Test
    func pointyRegionSieve() {
        
        let triangle = Triangle(2, -1, -1)
        let sieve = triangle.sieve(.region)
        let tile = triangle.transpose(.region,
                                      .tile)
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .region)
        #expect(sieve.tiles.count == 256)
        #expect(sieve.vertices.count == 153)
        #expect(sieve.tiles.contains(tile))
    }
    
    @Test
    func flatRegionSieve() {
        
        let triangle = Triangle(-1, -1, 1)
        let sieve = triangle.sieve(.region)
        let tile = triangle.transpose(.region,
                                      .tile)
        
        #expect(sieve.origin == triangle)
        
        #expect(sieve.scale == .region)
        #expect(sieve.tiles.count == 256)
        #expect(sieve.vertices.count == 153)
        #expect(sieve.tiles.contains(tile))
    }
}
