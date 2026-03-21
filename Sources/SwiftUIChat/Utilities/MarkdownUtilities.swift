//
//  MarkdownUtilities.swift
//  SwiftUIChat
//
//  Helpers for working with Markdown text, including converting it
//  to a plain-text representation suitable for export or accessibility.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Foundation

public enum MarkdownUtilities {
    /// Removes technical image analysis sections from content for cleaner exports.
    public static func cleanForExport(_ content: String) -> String {
        var cleaned = TextSanitizer.redactImageBase64(in: content)

        let detectedTextPattern = #"\*\*Detected text[^*]*\*\*\s*\n```[\s\S]*?```"#
        if let regex = try? NSRegularExpression(pattern: detectedTextPattern, options: []) {
            cleaned = regex.stringByReplacingMatches(
                in: cleaned,
                options: [],
                range: NSRange(cleaned.startIndex..., in: cleaned),
                withTemplate: ""
            )
        }

        let noTextPattern = #"\*\*Detected text\*\*\s*\nNo on-screen text was detected\."#
        if let regex = try? NSRegularExpression(pattern: noTextPattern, options: []) {
            cleaned = regex.stringByReplacingMatches(
                in: cleaned,
                options: [],
                range: NSRange(cleaned.startIndex..., in: cleaned),
                withTemplate: ""
            )
        }

        cleaned = cleaned.replacingOccurrences(
            of: "Follow-up on previously shared image:\n\n",
            with: ""
        )
        cleaned = cleaned.replacingOccurrences(
            of: "Follow-up on previously shared image:\n",
            with: ""
        )

        let multiNewlinePattern = #"\n{3,}"#
        if let regex = try? NSRegularExpression(pattern: multiNewlinePattern, options: []) {
            cleaned = regex.stringByReplacingMatches(
                in: cleaned,
                options: [],
                range: NSRange(cleaned.startIndex..., in: cleaned),
                withTemplate: "\n\n"
            )
        }

        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Returns a plain-text version of the given Markdown string.
    public static func plainText(from markdown: String) -> String {
        if let attributed = try? AttributedString(markdown: markdown) {
            return String(attributed.characters)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        var cleaned = markdown

        cleaned = cleaned.replacingOccurrences(
            of: "(?m)^#{1,6}\\s+",
            with: "",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "\\*\\*(.+?)\\*\\*",
            with: "$1",
            options: .regularExpression
        )
        cleaned = cleaned.replacingOccurrences(
            of: "__(.+?)__",
            with: "$1",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "\\*(.+?)\\*",
            with: "$1",
            options: .regularExpression
        )
        cleaned = cleaned.replacingOccurrences(
            of: "_(.+?)_",
            with: "$1",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "`([^`]+)`",
            with: "$1",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "\\[([^\\]]+)\\]\\([^)]+\\)",
            with: "$1",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "(?m)^[\\-\\*\\+]\\s+",
            with: "",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "(?m)^\\d+\\.\\s+",
            with: "",
            options: .regularExpression
        )

        cleaned = cleaned.replacingOccurrences(
            of: "(?m)^>\\s*",
            with: "",
            options: .regularExpression
        )

        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
