//
//  ChatTextToSpeechService.swift
//  SwiftUIChat
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Foundation

/// A protocol that consumers implement to provide text-to-speech capabilities
/// for read-aloud actions on message bubbles.
public protocol ChatTextToSpeechService: AnyObject, Sendable {
    @MainActor var isPlaying: Bool { get }
    @MainActor var currentMessageId: UUID? { get }
    @MainActor func speak(text: String, messageId: UUID)
    @MainActor func stopSpeaking()
}
