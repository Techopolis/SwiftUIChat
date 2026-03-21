//
//  PlatformSupport.swift
//  SwiftUIChat
//
//  Cross-platform type aliases and color definitions for iOS, macOS, and visionOS.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Foundation
import SwiftUI

#if canImport(AppKit)
import AppKit
public typealias PlatformImage = NSImage
#elseif canImport(UIKit)
import UIKit
public typealias PlatformImage = UIImage
#else
public typealias PlatformImage = Never
#endif

#if canImport(AppKit)
extension PlatformImage {
    nonisolated public static func platformImage(from data: Data) -> PlatformImage? {
        PlatformImage(data: data)
    }

    nonisolated public static func platformImage(contentsOf url: URL) -> PlatformImage? {
        PlatformImage(contentsOf: url)
    }

    nonisolated public func platformPNGData() -> Data? {
        guard let tiffRepresentation = tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffRepresentation) else {
            return nil
        }
        return bitmap.representation(using: .png, properties: [:])
    }
}
#elseif canImport(UIKit)
extension PlatformImage {
    nonisolated public static func platformImage(from data: Data) -> PlatformImage? {
        PlatformImage(data: data)
    }

    nonisolated public static func platformImage(contentsOf url: URL) -> PlatformImage? {
        PlatformImage(contentsOfFile: url.path)
    }

    nonisolated public func platformPNGData() -> Data? {
        pngData()
    }
}
#endif

extension Image {
    public init(platformImage: PlatformImage) {
        #if canImport(AppKit)
        self.init(nsImage: platformImage)
        #elseif canImport(UIKit)
        self.init(uiImage: platformImage)
        #else
        fatalError("PlatformImage not supported on this platform")
        #endif
    }
}

extension Color {
    public static var platformWindowBackground: Color {
        #if canImport(AppKit)
        return Color(NSColor.windowBackgroundColor)
        #elseif canImport(UIKit)
        return Color(.systemBackground)
        #else
        return .black
        #endif
    }

    public static var platformTextBackground: Color {
        #if canImport(AppKit)
        return Color(NSColor.textBackgroundColor)
        #elseif canImport(UIKit)
        return Color(.secondarySystemBackground)
        #else
        return .black
        #endif
    }

    public static var platformControlBackground: Color {
        #if canImport(AppKit)
        return Color(NSColor.controlBackgroundColor)
        #elseif canImport(UIKit)
        return Color(.tertiarySystemBackground)
        #else
        return .black
        #endif
    }

    public static var platformSeparator: Color {
        #if canImport(AppKit)
        return Color(NSColor.separatorColor)
        #elseif canImport(UIKit)
        return Color(.separator)
        #else
        return .clear
        #endif
    }

    public static var platformTertiaryLabel: Color {
        #if canImport(AppKit)
        return Color(NSColor.tertiaryLabelColor)
        #elseif canImport(UIKit)
        return Color(.tertiaryLabel)
        #else
        return .secondary
        #endif
    }
}
