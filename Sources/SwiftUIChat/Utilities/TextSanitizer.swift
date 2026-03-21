//
//  TextSanitizer.swift
//  SwiftUIChat
//
//  Utility for removing raw image/base64 blobs from text to keep chats readable.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Foundation

public enum TextSanitizer {
    /// Redacts data-URI image payloads and large base64 blobs that can leak into chat.
    public static func redactImageBase64(in text: String) -> String {
        var output = text

        let dataUriImagePattern = #"\!\[[^\]]*\]\(\s*data:image\/[a-zA-Z0-9.+-]+;base64,[^)]+\)"#
        let redactedImagePattern = #"\!\[[^\]]*\]\([^)]*image data omitted[^)]*\)"#
        let emptyImagePattern = #"\!\[[^\]]*\]\(\s*\)"#
        let danglingImagePattern = #"(?m)!\[[^\]]*\]\(\s*$"#
        let danglingImageLinePattern = #"(?m)^!\[[^\]]*\]\([^\)]*$"#
        let rawDataUriPattern = #"data:image\/[a-zA-Z0-9.+-]+;base64,[A-Za-z0-9+/=\s]+"#
        for pattern in [dataUriImagePattern, redactedImagePattern, emptyImagePattern, danglingImagePattern, danglingImageLinePattern] {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                output = regex.stringByReplacingMatches(
                    in: output,
                    options: [],
                    range: NSRange(output.startIndex..., in: output),
                    withTemplate: ""
                )
            }
        }
        if let regex = try? NSRegularExpression(pattern: rawDataUriPattern, options: [.caseInsensitive]) {
            output = regex.stringByReplacingMatches(
                in: output,
                options: [],
                range: NSRange(output.startIndex..., in: output),
                withTemplate: ""
            )
        }

        return output
    }
}
