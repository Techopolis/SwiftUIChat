//
//  ChatBubbleStyle.swift
//  SwiftUIChat
//
//  Gradient styles for avatar circles on message bubbles.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import SwiftUI

/// A gradient style used for avatar circles in chat bubbles.
public struct ChatBubbleStyle: Sendable {
    public let icon: String
    public let gradient: [Color]
    public let colorName: String

    public init(icon: String, gradient: [Color], colorName: String) {
        self.icon = icon
        self.gradient = gradient
        self.colorName = colorName
    }

    public static let fallback = ChatBubbleStyle(
        icon: "sparkles",
        gradient: [
            Color(red: 0.66, green: 0.35, blue: 0.97),
            Color(red: 0.36, green: 0.55, blue: 0.99)
        ],
        colorName: "Purple to Blue"
    )
}

/// The 12 built-in avatar gradient styles.
public let chatBubbleStyles: [ChatBubbleStyle] = [
    ChatBubbleStyle(icon: "sparkles", gradient: [Color(red: 0.62, green: 0.32, blue: 0.95), Color(red: 0.36, green: 0.56, blue: 1.00)], colorName: "Purple to Blue"),
    ChatBubbleStyle(icon: "bolt.fill", gradient: [Color(red: 1.00, green: 0.71, blue: 0.18), Color(red: 1.00, green: 0.39, blue: 0.23)], colorName: "Orange to Red"),
    ChatBubbleStyle(icon: "globe", gradient: [Color(red: 0.22, green: 0.74, blue: 0.87), Color(red: 0.11, green: 0.46, blue: 0.98)], colorName: "Cyan to Blue"),
    ChatBubbleStyle(icon: "calendar.badge.clock", gradient: [Color(red: 0.02, green: 0.74, blue: 0.47), Color(red: 0.00, green: 0.53, blue: 0.36)], colorName: "Green to Emerald"),
    ChatBubbleStyle(icon: "wand.and.stars", gradient: [Color(red: 0.99, green: 0.29, blue: 0.65), Color(red: 0.63, green: 0.36, blue: 0.95)], colorName: "Pink to Purple"),
    ChatBubbleStyle(icon: "brain.head.profile", gradient: [Color(red: 0.99, green: 0.56, blue: 0.20), Color(red: 0.86, green: 0.22, blue: 0.48)], colorName: "Orange to Rose"),
    ChatBubbleStyle(icon: "list.bullet.rectangle", gradient: [Color(red: 0.47, green: 0.34, blue: 0.94), Color(red: 0.24, green: 0.73, blue: 0.96)], colorName: "Indigo to Cyan"),
    ChatBubbleStyle(icon: "chart.bar.fill", gradient: [Color(red: 0.16, green: 0.69, blue: 0.38), Color(red: 0.00, green: 0.45, blue: 0.25)], colorName: "Green to Forest"),
    ChatBubbleStyle(icon: "book.closed", gradient: [Color(red: 0.18, green: 0.56, blue: 0.99), Color(red: 0.10, green: 0.21, blue: 0.92)], colorName: "Blue to Navy"),
    ChatBubbleStyle(icon: "mic.fill", gradient: [Color(red: 0.99, green: 0.42, blue: 0.33), Color(red: 0.99, green: 0.22, blue: 0.47)], colorName: "Red to Pink"),
    ChatBubbleStyle(icon: "leaf.fill", gradient: [Color(red: 0.11, green: 0.80, blue: 0.60), Color(red: 0.01, green: 0.62, blue: 0.37)], colorName: "Teal to Green"),
    ChatBubbleStyle(icon: "camera.viewfinder", gradient: [Color(red: 0.17, green: 0.44, blue: 0.96), Color(red: 0.52, green: 0.27, blue: 0.94)], colorName: "Blue to Violet"),
]

/// Returns the style for a given index, wrapping around safely.
public func chatBubbleStyle(for styleIndex: Int) -> ChatBubbleStyle {
    guard !chatBubbleStyles.isEmpty else { return .fallback }
    return chatBubbleStyles[styleIndex % chatBubbleStyles.count]
}
