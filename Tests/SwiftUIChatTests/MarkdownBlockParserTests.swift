//
//  MarkdownBlockParserTests.swift
//  SwiftUIChatTests
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Testing
@testable import SwiftUIChat

@Suite("MarkdownBlockParser")
struct MarkdownBlockParserTests {

    @Test("Parses headings")
    func headings() {
        let blocks = MarkdownBlockParser.parse("# Title\n## Subtitle")
        #expect(blocks.count == 2)
        if case .heading(let level, let text) = blocks[0] {
            #expect(level == 1)
            #expect(text == "Title")
        } else {
            Issue.record("Expected heading block")
        }
    }

    @Test("Parses code blocks")
    func codeBlocks() {
        let blocks = MarkdownBlockParser.parse("```swift\nlet x = 1\n```")
        #expect(blocks.count == 1)
        if case .codeBlock(let language, let code) = blocks[0] {
            #expect(language == "swift")
            #expect(code == "let x = 1")
        } else {
            Issue.record("Expected code block")
        }
    }

    @Test("Parses unordered lists")
    func unorderedLists() {
        let blocks = MarkdownBlockParser.parse("- Item one\n- Item two")
        #expect(blocks.count == 2)
        if case .unorderedListItem(let text, _) = blocks[0] {
            #expect(text == "Item one")
        } else {
            Issue.record("Expected unordered list item")
        }
    }

    @Test("Parses tables")
    func tables() {
        let md = "| Name | Age |\n| --- | --- |\n| Alice | 30 |"
        let blocks = MarkdownBlockParser.parse(md)
        #expect(blocks.count == 1)
        if case .table(let header, _, let rows) = blocks[0] {
            #expect(header == ["Name", "Age"])
            #expect(rows.count == 1)
        } else {
            Issue.record("Expected table block")
        }
    }

    @Test("Parses blockquotes")
    func blockquotes() {
        let blocks = MarkdownBlockParser.parse("> Hello world")
        #expect(blocks.count == 1)
        if case .blockquote(let text) = blocks[0] {
            #expect(text == "Hello world")
        } else {
            Issue.record("Expected blockquote")
        }
    }
}
