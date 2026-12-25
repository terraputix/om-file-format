import Foundation
import Testing
@testable import OmFileFormat

@Suite struct MetadataLocationTests {
    private let invalidLocations = [
        OmOffsetSize(offset: UInt64(Int.max) + 1, size: 8),
        OmOffsetSize(offset: 8, size: UInt64(Int.max) + 1)
    ]

    @Test func unaddressableRoot() async throws {
        for location in invalidLocations {
            let backend = DataAsClass(data: Data())
            let writer = OmFileWriter(fn: backend, initialCapacity: 64)
            try writer.writeTrailer(rootVariable: location)
            await #expect(throws: OmFileFormatSwiftError.self) {
                _ = try await OmFileReader(fn: backend)
            }
        }
    }

    @Test func unaddressableChild() async throws {
        let backend = DataAsClass(data: Data())
        let writer = OmFileWriter(fn: backend, initialCapacity: 64)
        let group = try writer.writeNone(name: "group", children: invalidLocations)
        try writer.writeTrailer(rootVariable: group)
        let reader = try await OmFileReader(fn: backend)
        for index in invalidLocations.indices {
            await #expect(throws: OmFileFormatSwiftError.self) {
                _ = try await reader.getChild(UInt32(index))
            }
        }
    }
}
