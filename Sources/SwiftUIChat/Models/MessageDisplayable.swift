//
//  MessageDisplayable.swift
//  SwiftUIChat
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import Foundation

/// A protocol describing a single attachment that can be displayed in a message bubble.
public protocol AttachmentDisplayable {
    var id: UUID { get }
    var filename: String { get }
    var fileSizeDescription: String { get }
    var storedFileURL: URL? { get }
    var isImage: Bool { get }
    var previewImage: PlatformImage? { get }
    var displayIcon: PlatformImage { get }
    var altText: String? { get }
}

/// A protocol describing a single message that can be displayed in a chat bubble.
public protocol MessageDisplayable {
    associatedtype AttachmentType: AttachmentDisplayable
    var id: UUID { get }
    var content: String { get }
    var isFromUser: Bool { get }
    var timestamp: Date { get }
    var attachmentItems: [AttachmentType] { get }
}
