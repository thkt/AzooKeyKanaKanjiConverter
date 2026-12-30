//
//  LOUDSTests.swift
//  KanaKanjiConverterModuleTests
//
//  Created by ensan on 2023/02/02.
//  Copyright © 2023 ensan. All rights reserved.
//

@testable import KanaKanjiConverterModule
import XCTest

final class LOUDSTests: XCTestCase {
    static let resourceURL = Bundle.module.resourceURL!.standardizedFileURL.appendingPathComponent("DictionaryMock", isDirectory: true)
    func requestOptions() -> ConvertRequestOptions {
        .default
    }

    func loadCharIDs() -> [Character: UInt8] {
        do {
            let string = try String(contentsOf: Self.resourceURL.appendingPathComponent("louds/charID.chid", isDirectory: false), encoding: String.Encoding.utf8)
            return [Character: UInt8](uniqueKeysWithValues: string.enumerated().map {($0.element, UInt8($0.offset))})
        } catch {
            print("ファイルが見つかりませんでした")
            return [:]
        }
    }

    func testOnlyBundledShardsAreReusedAfterSuccessfulLoad() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let louds = directory.appendingPathComponent("louds")
        try FileManager.default.createDirectory(at: louds, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let trie = try XCTUnwrap(LOUDS.load("シ", dictionaryURL: Self.resourceURL))
        let chars = loadCharIDs()
        let index = try XCTUnwrap(trie.searchNodeIndex(chars: "シカイ".map { chars[$0, default: .max] }))
        let name = "シ\(index / DictionaryBuilder.entriesPerShard).loudstxt3"
        let url = louds.appendingPathComponent(DictionaryBuilder.escapedIdentifier("シ") + String(index / DictionaryBuilder.entriesPerShard) + ".loudstxt3")
        let bundled = DicdataStore(dictionaryURL: directory, preloadDictionary: false, immutableShards: true)
        let custom = DicdataStore(dictionaryURL: directory)
        func words(_ store: DicdataStore) -> [String] {
            store.getDicdataFromLoudstxt3(identifier: "シ", indices: [index], state: store.prepareState()).map(\.word)
        }
        XCTAssertTrue(words(bundled).isEmpty)
        try FileManager.default.copyItem(at: Self.resourceURL.appendingPathComponent("louds/" + name), to: url)
        let expected = words(custom)
        XCTAssertTrue(expected.contains("司会"))
        XCTAssertEqual(words(bundled), expected)
        try FileManager.default.removeItem(at: url)
        XCTAssertTrue(words(custom).isEmpty)
        XCTAssertEqual(words(bundled), expected)
    }

    func testSearchNodeIndex() throws {
        // データリソースの場所を指定する
        print("Options: ", requestOptions())
        let louds = LOUDS.load("シ", dictionaryURL: Self.resourceURL)
        XCTAssertNotNil(louds)
        guard let louds else { return }
        let charIDs = loadCharIDs()
        let key = "シカイ"
        let chars = key.map {charIDs[$0, default: .max]}
        let index = louds.searchNodeIndex(chars: chars)
        XCTAssertNotNil(index)
        guard let index else { return }

        let shard = index / DictionaryBuilder.entriesPerShard
        let local = index % DictionaryBuilder.entriesPerShard
        let dicdata: [DicdataElement] = LOUDS.getDataForLoudstxt3("シ" + "\(shard)", indices: [local], dictionaryURL: Self.resourceURL)
        XCTAssertTrue(dicdata.contains {$0.word == "司会"})
        XCTAssertTrue(dicdata.contains {$0.word == "視界"})
        XCTAssertTrue(dicdata.contains {$0.word == "死界"})
    }
}
