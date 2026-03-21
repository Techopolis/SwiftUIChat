//
//  StatusMessageView.swift
//  SwiftUIChat
//
//  Shows a processing status message inside the assistant bubble
//  while the AI is working. Replaced by real content once tokens
//  start streaming.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import SwiftUI

/// A pulsing status indicator for processing states in a chat bubble.
public struct StatusMessageView: View {
    public let text: String
    @State private var isPulsing = false

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        HStack(spacing: 8) {
            ProgressView()
                .controlSize(.small)
                .tint(.secondary)
            Text(text)
                .font(.subheadline)
                .italic()
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .opacity(isPulsing ? 0.5 : 1.0)
        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)
        .onAppear { isPulsing = true }
        .transition(.opacity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
