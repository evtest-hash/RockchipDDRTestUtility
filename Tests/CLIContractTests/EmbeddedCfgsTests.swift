import DDRCore
import Foundation
import XCTest
@testable import RockchipDDRTestUtilityCLI

final class EmbeddedCfgsTests: XCTestCase {
    private let source = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("DDRTestFiles", isDirectory: true)

    private func files(in root: URL) throws -> Set<String> {
        let paths = try XCTUnwrap(FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles]))
        let depth = root.pathComponents.count
        var names = Set<String>()
        for case let file as URL in paths {
            guard try file.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else { continue }
            names.insert(file.pathComponents.dropFirst(depth).joined(separator: "/"))
        }
        return names
    }

    func testEmbeddedFilesMatchSourceTree() throws {
        // Bypass the usual on-disk lookup so the checkout cannot mask a stale blob.
        let root = try XCTUnwrap(EmbeddedCfgs.rootURL())
        let expected = try files(in: source)
        let actual = try files(in: root)
        XCTAssertFalse(expected.isEmpty)
        XCTAssertEqual(expected.subtracting(actual), [], "Missing embedded files")
        XCTAssertEqual(actual.subtracting(expected), [], "Unexpected embedded files")
        for path in expected.intersection(actual) {
            XCTAssertTrue(FileManager.default.contentsEqual(atPath: source.appendingPathComponent(path).path,
                                                            andPath: root.appendingPathComponent(path).path), path)
        }
    }

    func testEmbeddedLibrarySupportsEachDetectProfile() throws {
        let root = try XCTUnwrap(EmbeddedCfgs.rootURL())
        let repository = CfgRepository(rootURL: root)
        let solder = try repository.discoverTestFiles()
        let parser = CfgBinaryParser()
        for profile in DetectProfiles.all.values {
            let soc = profile.soc
            let detect = root.appendingPathComponent(soc).appendingPathComponent(profile.detectCfgName)
            XCTAssertNotNil(try parser.parse(url: detect).payload(named: "osregdump"), soc)
            let test = try XCTUnwrap(solder.first { $0.socName == soc }, soc)
            XCTAssertFalse(try parser.parse(url: URL(fileURLWithPath: test.absolutePath)).items.isEmpty, soc)
            if CfgRepository(rootURL: source).eyescanCfgURL(forSoc: soc) != nil {
                let eye = try XCTUnwrap(repository.eyescanCfgURL(forSoc: soc), soc)
                XCTAssertNotNil(try parser.parse(url: eye).eyescanPayloads(), soc)
            }
        }
    }
}
