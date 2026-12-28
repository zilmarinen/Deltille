//
//  HexagonTests.swift
//
//  Created by Zack Brown on 12/06/2024.
//

import Collections
@testable import Deltille
import Euclid
import Testing

struct HexagonTests {
    
    typealias Vertex = Hexagon.Vertex
    
    // MARK: Edges
    
    @Test
    func edgesShareVerticesWithNeighbours() {
        
        let hexagon = Hexagon.zero
        
        for edge in hexagon.edges {
            
            let adjacent = hexagon.neighbour(edge)
            
            let vertices = Set(edge.corners.map {
                
                hexagon.vertex($0)
            })
            
            #expect(vertices.isSubset(of: adjacent.vertices()))
        }
    }
    
    // MARK: Corners / Edges
    
    @Test
    func cornerIDs() {
        
        #expect(Hexagon.Corner.c0.id == "0")
        #expect(Hexagon.Corner.c3.id == "3")
        #expect(Hexagon.Corner.c5.id == "5")
    }
    
    @Test
    func cornerCorners() {
        
        #expect(Hexagon.Corner.c0.corners == [.c1, .c5])
        #expect(Hexagon.Corner.c1.corners == [.c2, .c0])
        #expect(Hexagon.Corner.c2.corners == [.c3, .c1])
        #expect(Hexagon.Corner.c3.corners == [.c4, .c2])
        #expect(Hexagon.Corner.c4.corners == [.c5, .c3])
        #expect(Hexagon.Corner.c5.corners == [.c0, .c4])
    }
    
    @Test
    func cornerEdges() {
        
        #expect(Hexagon.Corner.c0.edges == [.e0, .e5])
        #expect(Hexagon.Corner.c1.edges == [.e1, .e0])
        #expect(Hexagon.Corner.c2.edges == [.e2, .e1])
        #expect(Hexagon.Corner.c3.edges == [.e3, .e2])
        #expect(Hexagon.Corner.c4.edges == [.e4, .e3])
        #expect(Hexagon.Corner.c5.edges == [.e5, .e4])
    }
    
    @Test
    func edgeIDs() {
        
        #expect(Hexagon.Edge.e0.id == "0")
        #expect(Hexagon.Edge.e3.id == "3")
        #expect(Hexagon.Edge.e5.id == "5")
    }
    
    @Test
    func edgeCorners() {
        
        #expect(Hexagon.Edge.e0.corners == [.c1, .c0])
        #expect(Hexagon.Edge.e1.corners == [.c2, .c1])
        #expect(Hexagon.Edge.e2.corners == [.c3, .c2])
        #expect(Hexagon.Edge.e3.corners == [.c4, .c3])
        #expect(Hexagon.Edge.e4.corners == [.c5, .c4])
        #expect(Hexagon.Edge.e5.corners == [.c0, .c5])
    }
    
    @Test
    func edgeEdges() {
        
        #expect(Hexagon.Edge.e0.edges == [.e1, .e5])
        #expect(Hexagon.Edge.e1.edges == [.e2, .e0])
        #expect(Hexagon.Edge.e2.edges == [.e3, .e1])
        #expect(Hexagon.Edge.e3.edges == [.e4, .e2])
        #expect(Hexagon.Edge.e4.edges == [.e5, .e3])
        #expect(Hexagon.Edge.e5.edges == [.e0, .e4])
    }
    
    // MARK: Distance
    
    @Test
    func distance() {
        
        let lhs = Hexagon(2, -2, 0)
        let rhs = Hexagon(-1, 2, -1)
        
        #expect(lhs.distance(lhs) == 0)
        #expect(lhs.distance(rhs) == 4)
    }
    
    @Test
    func disc() {
        
        let hexagon = Hexagon.zero
        
        #expect(hexagon.disc(0).count == 1)
        #expect(hexagon.disc(1).count == 7)
        #expect(hexagon.disc(2).count == 19)
        #expect(hexagon.disc(3).count == 37)
    }
    
    // MARK: Contains Vector
    
    @Test
    func hexagonTileContainsVector() {
        
        let scale = Scale.tile
        let hexagon = Hexagon(19, 0, -19)
        let center = hexagon.vertex.vector()
        let neighbour = hexagon.neighbour(.e0)
        let outside = neighbour.vertex.vector()
        
        #expect(hexagon.contains(center,
                                 scale))
        
        #expect(!hexagon.contains(.zero,
                                  scale))
        
        #expect(!hexagon.contains(outside,
                                  scale))
        
        for corner in hexagon.corners {
            
            let vertex = hexagon.vertex(corner,
                                        scale)
            
            #expect(hexagon.contains(vertex.vector(),
                                     scale))
        }
    }
    
    @Test
    func hexagonChunkContainsVector() {
        
        let scale = Scale.chunk
        let hexagon = Hexagon(5, -3, -2)
        let center = hexagon.transpose(scale,
                                       .tile).vertex.vector()
        let neighbour = hexagon.neighbour(.e0)
        let outside = neighbour.transpose(scale,
                                          .tile).vertex.vector()
        
        #expect(hexagon.contains(center,
                                 scale))
        
        #expect(!hexagon.contains(.zero,
                                  scale))
        
        #expect(!hexagon.contains(outside,
                                  scale))
        
        for corner in hexagon.corners {
            
            let vertex = hexagon.vertex(corner,
                                        scale)
            
            #expect(hexagon.contains(vertex.vector(),
                                     scale))
        }
    }
    
    @Test
    func hexagonRegionContainsVector() {
        
        let scale = Scale.region
        let hexagon = Hexagon(2, -1, -1)
        let center = hexagon.transpose(scale,
                                       .tile).vertex.vector()
        let neighbour = hexagon.neighbour(.e0)
        let outside = neighbour.transpose(scale,
                                          .tile).vertex.vector()
        
        #expect(hexagon.contains(center,
                                 scale))
        
        #expect(!hexagon.contains(.zero,
                                  scale))
        
        #expect(!hexagon.contains(outside,
                                  scale))
        
        for corner in hexagon.corners {
            
            let vertex = hexagon.vertex(corner,
                                        scale)
            
            #expect(hexagon.contains(vertex.vector(),
                                     scale))
        }
    }
    
    @Test
    func vectorRoundTrip() {
        
        // A world-space vector just inside a corner converts back to the same tile.
        let t = 0.9999
        
        let hexagon0 = Hexagon(3, -2, -1)
        let vector0 = hexagon0.vertex.vector().lerp(hexagon0.vertex(.c2).vector(),
                                                    t)
        
        let hexagon1 = Hexagon(-5, 2, 3)
        let vector1 = hexagon1.vertex.vector().lerp(hexagon1.vertex(.c1).vector(),
                                                    t)
        
        #expect(Hexagon(vector0) == hexagon0)
        
        #expect(Hexagon(vector1) == hexagon1)
    }
    
    @Test
    func closestTileVertex() {
        
        let scale = Scale.tile
        let tile = Hexagon(19, 0, -19)
        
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
        let tile = Hexagon(-3, 2, 1)
        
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
        let tile = Hexagon(2, -1, -1)
        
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
        
        let hexagon = Hexagon(3, -2, -1)
        
        let center = hexagon.center(.tile)
        
        #expect(center.x.isEqual(to: 4.5,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: -0.8660254,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func chunkCenter() {
        
        let chunk = Hexagon(3, -2, -1)
        
        let center = chunk.center(.chunk)
        
        // the centre is relative to the centre of the parent region
        #expect(center.x.isEqual(to: 4.5,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: -6.0621778,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func regionCenter() {
        
        let region = Hexagon(1, 0, -1)
        
        let center = region.center(.region)
        
        #expect(center.x.isEqual(to: 13.5,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: 0.0,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: 14.7224319,
                                 withPrecision: 0.0001))
    }
    
    @Test
    func chunkCenterIsRelative() {
        
        let chunk = Hexagon(3, -2, -1)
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
        
        let chunk = Hexagon(3, -2, -1)
        
        let center = chunk.center(.chunk, 2.0)
        let expected = chunk.center(.chunk) * 2.0
        
        #expect(center.x.isEqual(to: expected.x,
                                 withPrecision: 0.0001))
        
        #expect(center.y.isEqual(to: expected.y,
                                 withPrecision: 0.0001))
        
        #expect(center.z.isEqual(to: expected.z,
                                 withPrecision: 0.0001))
    }
    
    // MARK: Neighbours
    
    @Test
    func neighbours() {
        
        let hexagon = Hexagon(2, -1, -1)
        
        let tiles: OrderedSet<Hexagon> = [.init(3, -2, -1),
                                          .init(2, -2, 0),
                                          .init(1, -1, 0),
                                          .init(1, 0, -1),
                                          .init(2, 0, -2),
                                          .init(3, -1, -2)]
        
        let neighbours = OrderedSet(hexagon.edges.map {
            
            hexagon.neighbour($0)
        })
        
        #expect(neighbours == tiles)
        
        #expect(hexagon.adjacent == tiles)
    }
    
    // MARK: Vertices / Corners
    
    @Test
    func tileVerticesAndCorners() {
        
        let hexagon = Hexagon(-3, 2, 1)
        
        let vertices: OrderedSet<Vertex> = [.init(-2, 2, 1),
                                            .init(-3, 1, 1),
                                            .init(-3, 2, 2),
                                            .init(-4, 2, 1),
                                            .init(-3, 3, 1),
                                            .init(-3, 2, 0)]
        
        let hexagonCorners = OrderedSet(vertices.map {
            
            hexagon.corner($0,
                           .tile)!
        })
        
        let hexagonVertices = OrderedSet(hexagon.corners.map {
            
            hexagon.vertex($0,
                           .tile)
        })
        
        #expect(hexagonCorners == hexagon.corners)
        
        #expect(hexagonVertices == vertices)
        
        #expect(hexagonVertices == hexagon.vertices(.tile))
        
        #expect(hexagon.corner(.zero) == nil)
    }
    
    @Test
    func chunkVerticesAndCorners() {
        
        let hexagon = Hexagon(5, -3, -2)
        
        let vertices: OrderedSet<Vertex> = [.init(22, 1, -21),
                                            .init(21, -3, -20),
                                            .init(20, -2, -16),
                                            .init(16, -1, -17),
                                            .init(17, 3, -18),
                                            .init(18, 2, -22)]
        
        let hexagonCorners = OrderedSet(vertices.map {
            
            hexagon.corner($0,
                           .chunk)!
        })
        
        let hexagonVertices = OrderedSet(hexagon.corners.map {
            
            hexagon.vertex($0,
                           .chunk)
        })
        
        #expect(hexagonCorners == hexagon.corners)
        
        #expect(hexagonVertices == vertices)
        
        #expect(hexagonVertices == hexagon.vertices(.chunk))
        
        #expect(hexagon.corner(.zero) == nil)
    }
    
    // MARK: Size
    
    @Test
    func sizeForScale() {
        
        #expect(Hexagon.size(for: .tile) == 1)
        
        #expect(Hexagon.size(for: .chunk) == 3)
        
        #expect(Hexagon.size(for: .region) == 7)
    }
    
    // MARK: Child / Parent
    
    @Test
    func childParentRoundTrip() {
        
        // The parent of the centre tile of each chunk is the chunk itself
        let chunks: Set<Hexagon> = [.init(3, -2, -1),
                                    .init(3, -3, 0),
                                    .init(4, -3, -1)]
        
        for chunk in chunks {
            
            #expect(chunk.child(2).parent(2) == chunk)
        }
    }
    
    // MARK: Transposing
    
    @Test
    func transposeRegionToTile() {
        
        let regions: Set<Hexagon> = [.init(1, 0, -1),
                                     .init(1, -1, 0),
                                     .init(2, -1, -1)]
        
        let transposed = regions.transpose(.region,
                                           .tile)
        
        // The centre tile of each region
        let tiles: Set<Hexagon> = [.init(9, 4, -13),
                                   .init(13, -9, -4),
                                   .init(22, -5, -17)]
        
        #expect(transposed == tiles)
    }
    
    @Test
    func transposeRegionToChunk() {
        
        let regions: Set<Hexagon> = [.init(1, 0, -1),
                                     .init(1, -1, 0),
                                     .init(2, -1, -1)]
        
        let transposed = regions.transpose(.region,
                                           .chunk)
        
        // The centre chunk of each region
        let chunks: Set<Hexagon> = [.init(3, -1, -2),
                                    .init(2, -3, 1),
                                    .init(5, -4, -1)]
        
        #expect(transposed == chunks)
    }
    
    @Test
    func transposeChunkToRegion() {
        
        let chunks: Set<Hexagon> = [.init(3, -2, -1),
                                    .init(3, -3, 0),
                                    .init(4, -3, -1)]
        
        let transposed = chunks.transpose(.chunk,
                                          .region)
        
        // The parent region of each chunk
        let regions: Set<Hexagon> = [.init(1, 0, -1),
                                     .init(1, -1, 0),
                                     .init(2, -1, -1)]
        
        #expect(transposed == regions)
    }
    
    @Test
    func transposeChunkToTile() {
        
        let chunks: Set<Hexagon> = [.init(3, -2, -1),
                                    .init(3, -3, 0),
                                    .init(4, -3, -1)]
        
        let transposed = chunks.transpose(.chunk,
                                          .tile)
        
        // The centre tile of each chunk
        let tiles: Set<Hexagon> = [.init(12, -1, -11),
                                   .init(15, -6, -9),
                                   .init(17, -3, -14)]
        
        #expect(transposed == tiles)
    }
    
    @Test
    func transposeTileToChunk() {
        
        let tiles: Set<Hexagon> = [.init(14, -3, -11),
                                   .init(15, -4, -11),
                                   .init(15, -3, -12)]
        
        let transposed = tiles.transpose(.tile,
                                         .chunk)
        
        // The parent chunk of each tile
        let chunks: Set<Hexagon> = [.init(3, -2, -1),
                                    .init(3, -3, 0),
                                    .init(4, -3, -1)]
        
        #expect(transposed == chunks)
    }
    
    @Test
    func transposeTileToRegion() {
        
        let tiles: Set<Hexagon> = [.init(14, -3, -11),
                                   .init(15, -4, -11),
                                   .init(15, -3, -12)]
        
        let transposed = tiles.transpose(.tile,
                                         .region)
        
        // The parent region of each tile
        let regions: Set<Hexagon> = [.init(1, 0, -1),
                                     .init(1, -1, 0),
                                     .init(2, -1, -1)]
        
        #expect(transposed == regions)
    }
    
    // MARK: Sieve
    
    @Test
    func tileSieve() {
        
        let hexagon = Hexagon.zero
        let sieve = hexagon.sieve(.tile)
        
        #expect(sieve.origin == hexagon)
        
        #expect(sieve.scale == .tile)
        #expect(sieve.tiles.count == 1)
        #expect(sieve.vertices.count == 6)
        #expect(sieve.tiles.contains(hexagon))
    }
    
    @Test
    func chunkSieve() {
        
        let hexagon = Hexagon.zero
        let sieve = hexagon.sieve(.chunk)
        
        #expect(sieve.origin == hexagon)
        
        #expect(sieve.scale == .chunk)
        #expect(sieve.tiles.count == 19)
        #expect(sieve.vertices.count == 54)
        #expect(sieve.tiles.contains(hexagon))
    }
    
    @Test
    func regionSieve() {
        
        let hexagon = Hexagon.zero
        let sieve = hexagon.sieve(.region)
        
        #expect(sieve.origin == hexagon)
        
        #expect(sieve.scale == .region)
        #expect(sieve.tiles.count == 133)
        #expect(sieve.vertices.count == 312)
        #expect(sieve.tiles.contains(hexagon))
    }
    
    // MARK: Winding
    
    @Test
    func hexagonVerticesWindClockwise() {
        
        // A mesh built from `vertices()` relies on the corners of a tile winding in a
        // consistent direction. The corners of a hexagon, in corner order, must wind clockwise
        // on the xz plane — the same direction as a ``Triangle`` — so the face normal points
        // along +y. A negative signed area corresponds to this clockwise winding.
        
        func signedArea(_ points: [Vector]) -> Double {
            
            var sum = 0.0
            
            for i in points.indices {
                
                let p0 = points[i]
                let p1 = points[(i + 1) % points.count]
                
                sum += p0.x * p1.z - p1.x * p0.z
            }
            
            return sum / 2.0
        }
        
        for scale in [Scale.tile, .chunk, .region] {
            
            for hexagon in [Hexagon.zero,
                            .init(5, -3, -2),
                            .init(-3, 2, 1)] {
                
                let points = hexagon.corners.map {
                    
                    hexagon.vertex($0,
                                   scale).vector()
                }
                
                #expect(signedArea(points) < 0.0)
            }
        }
    }
}
