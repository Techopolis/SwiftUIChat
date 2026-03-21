//
//  MessageBubbleView.swift
//  SwiftUIChat
//
//  A complete chat message bubble with user/assistant layout, markdown
//  rendering, attachment galleries, copy/share/read-aloud actions,
//  and full VoiceOver accessibility.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import SwiftUI
import Accessibility
import UniformTypeIdentifiers

#if canImport(AppKit)
import AppKit
#endif

#if canImport(UIKit)
import UIKit
#endif

/// A chat message bubble that renders user and assistant messages with
/// markdown, attachments, timestamps, and accessibility support.
public struct MessageBubbleView<MessageType: MessageDisplayable>: View {
    public let message: MessageType
    public let textToSpeechService: (any ChatTextToSpeechService)?
    public var isStreaming: Bool
    public var isShowingStatus: Bool
    public var agentIconName: String?
    public var agentStyleIndex: Int?
    @Environment(\.colorScheme) private var colorScheme
    @State private var showTimestamps = true
    @State private var showingCopyConfirmation = false
    private let maxBubbleWidth: CGFloat = 520

    public init(
        message: MessageType,
        textToSpeechService: (any ChatTextToSpeechService)? = nil,
        isStreaming: Bool = false,
        isShowingStatus: Bool = false,
        showTimestamps: Bool = true,
        agentIconName: String? = nil,
        agentStyleIndex: Int? = nil
    ) {
        self.message = message
        self.textToSpeechService = textToSpeechService
        self.isStreaming = isStreaming
        self.isShowingStatus = isShowingStatus
        self._showTimestamps = State(initialValue: showTimestamps)
        self.agentIconName = agentIconName
        self.agentStyleIndex = agentStyleIndex
    }

    private var imageAttachments: [MessageType.AttachmentType] {
        message.attachmentItems.filter { $0.isImage }
    }

    private var hasImages: Bool {
        !imageAttachments.isEmpty
    }

    private var hasAltText: Bool {
        imageAttachments.contains { $0.altText != nil && !($0.altText?.isEmpty ?? true) }
    }

    private var combinedAltText: String {
        imageAttachments
            .compactMap { $0.altText }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    public var body: some View {
        messageBubbleContent
            .modifier(MessageAccessibilityModifier(
                isFromUser: message.isFromUser,
                userLabel: message.isFromUser ? accessibilityLabel : "",
                copyAction: copyMessage,
                readAction: toggleReading,
                isReading: isReading
            ))
            #if os(iOS)
            .contentShape(Rectangle())
            #endif
            .contextMenu {
                if hasText {
                    Button(action: copyMessage) {
                        Label("Copy Text", systemImage: "doc.on.doc")
                    }
                }

                if hasImages {
                    Divider()

                    Button(action: copyImagesToClipboard) {
                        Label(imageAttachments.count == 1 ? "Copy Image" : "Copy Images", systemImage: "photo.on.rectangle")
                    }
                }

                if textToSpeechService != nil {
                    Divider()

                    Button(action: toggleReading) {
                        Label(isReading ? "Stop Reading" : "Read Aloud", systemImage: isReading ? "speaker.slash" : "speaker.wave.2")
                    }
                }

                if hasText {
                    ShareLink(item: displayContent) {
                        Label(hasImages ? "Share Text" : "Share", systemImage: "square.and.arrow.up")
                    }
                }

                if hasAltText {
                    Divider()

                    Button(action: copyAltText) {
                        Label("Copy Alt Text", systemImage: "text.below.photo")
                    }
                }
            }
    }

    private var messageBubbleContent: some View {
        VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 8) {
            if message.isFromUser {
                HStack(alignment: .bottom, spacing: 8) {
                    Spacer(minLength: 50)
                    userMessageContentView
                    userAvatarView
                }
            } else {
                HStack(alignment: .top, spacing: 10) {
                    aiAvatarView
                    assistantMessageContentView
                }
                .padding(.trailing, 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isFromUser ? .trailing : .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    // MARK: - User Message Layout

    private var userMessageContentView: some View {
        VStack(alignment: .trailing, spacing: 4) {
            userMessageBubble
            if showTimestamps {
                timestampView
            }
        }
        .frame(maxWidth: maxBubbleWidth, alignment: .trailing)
    }

    private var userMessageBubble: some View {
        VStack(
            alignment: .trailing,
            spacing: hasText && !message.attachmentItems.isEmpty ? 8 : 0
        ) {
            if hasText {
                messageMarkdownView
                    .accessibilityHidden(true)
            }

            if !message.attachmentItems.isEmpty {
                MessageAttachmentGallery(
                    attachments: message.attachmentItems,
                    isTrailing: true
                )
                .padding(.top, hasText ? 4 : 0)
                .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(messageBubbleBackground)
        .clipShape(RoundedBubbleShape(isFromUser: true))
        .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
    }

    // MARK: - Assistant Message Layout

    private var assistantMessageContentView: some View {
        VStack(alignment: .leading, spacing: 4) {
            assistantAccessibilityHeader

            assistantMessageBody

            if showTimestamps {
                timestampView
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var assistantAccessibilityHeader: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(assistantHeaderLabel)
            .accessibilityValue(cleanedPlainText(from: displayContent))
            .accessibilityAddTraits(.isHeader)
            .accessibilityAction(named: "Copy") { copyMessage() }
            .accessibilityAction(named: isReading ? "Stop reading" : "Read aloud") { toggleReading() }
    }

    private var assistantHeaderLabel: String {
        var label = "Assistant response"
        if showTimestamps {
            label += ", \(message.timestamp.formatted(.dateTime.hour().minute()))"
        }
        if hasImages {
            if hasAltText {
                label += ". Image description: \(combinedAltText)"
            } else {
                label += ". \(imageAttachments.count == 1 ? "Image attached" : "\(imageAttachments.count) images attached")"
            }
        }
        return label
    }

    private var assistantMessageBody: some View {
        VStack(
            alignment: .leading,
            spacing: hasText && !message.attachmentItems.isEmpty ? 8 : 0
        ) {
            if isShowingStatus {
                StatusMessageView(text: displayContent)
            } else if hasText {
                messageMarkdownView
            }

            if !isShowingStatus && !message.attachmentItems.isEmpty {
                MessageAttachmentGallery(
                    attachments: message.attachmentItems,
                    isTrailing: false
                )
                .padding(.top, hasText ? 4 : 0)
            }
        }
        .padding(.vertical, 4)
    }

    private var messageBubbleBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.0, green: 0.48, blue: 1.0),
                Color(red: 0.0, green: 0.42, blue: 0.92)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var timestampView: some View {
        Group {
            if message.isFromUser {
                Text(message.timestamp, format: .dateTime.hour().minute())
                    .font(.caption2)
                    .foregroundColor(timestampColor)
                    .accessibilityHidden(true)
                    .padding(.horizontal, 4)
            } else {
                HStack(spacing: 6) {
                    Text(message.timestamp, format: .dateTime.hour().minute())
                        .font(.caption2)
                        .foregroundColor(timestampColor)
                        .accessibilityHidden(true)
                    Spacer()
                    #if os(macOS)
                    if shouldShowMessageActions {
                        inlineActionButtons
                    }
                    #endif
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private var timestampColor: Color {
        message.isFromUser ? .white.opacity(0.75) : .secondary
    }

    private var displayContent: String {
        TextSanitizer.redactImageBase64(in: message.content)
    }

    @ViewBuilder
    private var messageMarkdownView: some View {
        if message.isFromUser {
            if let attributed = formattedMarkdown(from: displayContent) {
                MarkdownTextView(
                    attributedString: cleanedMarkdownDisplayString(from: attributed),
                    textColor: Color.white,
                    baseFontSize: 15,
                    textAlignment: .leading
                )
            } else {
                Text(displayContent)
                    .font(.body)
                    .textSelection(.enabled)
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.leading)
            }
        } else {
            StructuredMarkdownView(
                content: displayContent,
                textColor: Color.primary,
                isFromUser: false,
                isStreaming: isStreaming
            )
        }
    }

    private func cleanedMarkdownDisplayString(from attributed: AttributedString) -> AttributedString {
        var result = attributed
        var lineRanges: [Range<AttributedString.Index>] = []

        let characters = result.characters
        var lineStart = characters.startIndex
        var index = characters.startIndex

        while index < characters.endIndex {
            let char = characters[index]
            if char.isNewline {
                if lineStart < index {
                    lineRanges.append(lineStart ..< index)
                }
                lineStart = characters.index(after: index)
            }
            index = characters.index(after: index)
        }
        if lineStart < characters.endIndex {
            lineRanges.append(lineStart ..< characters.endIndex)
        }

        for range in lineRanges.reversed() {
            guard !range.isEmpty else { continue }
            let chars = result.characters
            var cursor = range.lowerBound

            var indentCount = 0
            while cursor < range.upperBound,
                  chars[cursor] == " ",
                  indentCount < 3 {
                cursor = chars.index(after: cursor)
                indentCount += 1
            }

            if cursor >= range.upperBound {
                continue
            }

            let afterIndent = cursor

            func removePrefix(upTo newStart: AttributedString.Index) {
                guard newStart > range.lowerBound else { return }
                let removeRange = range.lowerBound ..< newStart
                result.characters.removeSubrange(removeRange)
            }

            var digitCursor = afterIndent
            var sawDigit = false
            while digitCursor < range.upperBound,
                  chars[digitCursor].isNumber {
                sawDigit = true
                digitCursor = chars.index(after: digitCursor)
            }
            if sawDigit,
               digitCursor < range.upperBound,
               (chars[digitCursor] == "." || chars[digitCursor] == ")") {
                let afterMarker = chars.index(after: digitCursor)
                if afterMarker < range.upperBound,
                   chars[afterMarker] == " " {
                    let contentStart = chars.index(after: afterMarker)
                    removePrefix(upTo: contentStart)
                    continue
                }
            }

            if chars[afterIndent] == "-" ||
                chars[afterIndent] == "*" ||
                chars[afterIndent] == "+" {
                let markerEnd = chars.index(after: afterIndent)
                if markerEnd < range.upperBound,
                   chars[markerEnd] == " " {
                    let contentStart = chars.index(after: markerEnd)
                    removePrefix(upTo: contentStart)
                    continue
                }
            }

            if chars[afterIndent] == ">" {
                var contentStart = chars.index(after: afterIndent)
                if contentStart < range.upperBound,
                   chars[contentStart] == " " {
                    contentStart = chars.index(after: contentStart)
                }
                removePrefix(upTo: contentStart)
                continue
            }

            var hashCursor = afterIndent
            var hashCount = 0
            while hashCursor < range.upperBound,
                  chars[hashCursor] == "#",
                  hashCount < 6 {
                hashCount += 1
                hashCursor = chars.index(after: hashCursor)
            }
            if hashCount > 0,
               hashCursor < range.upperBound,
               chars[hashCursor] == " " {
                let contentStart = chars.index(after: hashCursor)
                removePrefix(upTo: contentStart)
                continue
            }
        }

        return result
    }

    private func formattedMarkdown(from original: String) -> AttributedString? {
        let normalized = original
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        var options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace
        )
        options.failurePolicy = .returnPartiallyParsedIfPossible
        return try? AttributedString(markdown: normalized, options: options)
    }

    private var aiAvatarView: some View {
        let gradientColors: [Color] = if let agentStyleIndex {
            chatBubbleStyle(for: agentStyleIndex).gradient
        } else {
            [.purple, .blue]
        }
        let iconName = agentIconName ?? "cpu"

        return Circle()
            .fill(
                LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: iconName)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
            )
            .accessibilityHidden(true)
    }

    private var userAvatarView: some View {
        Circle()
            .fill(
                LinearGradient(colors: [.green, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: "person.circle")
                    .font(.system(size: 14))
                    .foregroundColor(.white)
            )
            .accessibilityHidden(true)
    }

    #if os(macOS)
    private var inlineActionButtons: some View {
        HStack(spacing: 8) {
            Button(action: copyMessage) {
                Image(systemName: showingCopyConfirmation ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 11))
                    .foregroundColor(showingCopyConfirmation ? .green : .secondary)
            }
            .buttonStyle(.plain)
            .help(showingCopyConfirmation ? "Copied" : "Copy message")

            if textToSpeechService != nil {
                Button(action: toggleReading) {
                    Image(systemName: isReading ? "stop.fill" : "play.fill")
                        .font(.system(size: 11))
                        .foregroundColor(isReading ? .blue : .secondary)
                }
                .buttonStyle(.plain)
                .help(isReading ? "Stop reading" : "Read aloud")
            }
        }
        .accessibilityHidden(true)
    }
    #endif

    private var hasText: Bool {
        !displayContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var shouldShowMessageActions: Bool {
        let trimmed = displayContent.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty
    }

    private func copyMessage() {
        #if canImport(AppKit)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(displayContent, forType: .string)
        #elseif canImport(UIKit)
        UIPasteboard.general.string = displayContent
        #endif

        withAnimation(.easeInOut(duration: 0.2)) {
            showingCopyConfirmation = true
        }

        Task {
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation(.easeInOut(duration: 0.2)) {
                showingCopyConfirmation = false
            }
        }

        #if canImport(AppKit)
        NSAccessibility.post(
            element: NSApp!,
            notification: .announcementRequested,
            userInfo: [
                .announcement: "Message copied to clipboard",
                .priority: NSAccessibilityPriorityLevel.medium.rawValue
            ]
        )
        #elseif canImport(UIKit)
        UIAccessibility.post(notification: .announcement, argument: "Message copied to clipboard")
        #endif
    }

    private func copyImagesToClipboard() {
        #if canImport(UIKit)
        var images: [UIImage] = []
        for attachment in imageAttachments {
            if let url = attachment.storedFileURL,
               let image = UIImage(contentsOfFile: url.path) {
                images.append(image)
            }
        }
        if !images.isEmpty {
            UIPasteboard.general.images = images
            UIAccessibility.post(notification: .announcement, argument: images.count == 1 ? "Image copied to clipboard" : "Images copied to clipboard")
        }
        #elseif canImport(AppKit)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        for attachment in imageAttachments {
            if let url = attachment.storedFileURL,
               let image = NSImage(contentsOf: url) {
                pasteboard.writeObjects([image])
            }
        }
        NSAccessibility.post(
            element: NSApp!,
            notification: .announcementRequested,
            userInfo: [
                .announcement: imageAttachments.count == 1 ? "Image copied to clipboard" : "Images copied to clipboard",
                .priority: NSAccessibilityPriorityLevel.medium.rawValue
            ]
        )
        #endif
    }

    private func copyAltText() {
        guard hasAltText else { return }

        #if canImport(AppKit)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(combinedAltText, forType: .string)
        NSAccessibility.post(
            element: NSApp!,
            notification: .announcementRequested,
            userInfo: [
                .announcement: "Alt text copied to clipboard",
                .priority: NSAccessibilityPriorityLevel.medium.rawValue
            ]
        )
        #elseif canImport(UIKit)
        UIPasteboard.general.string = combinedAltText
        UIAccessibility.post(notification: .announcement, argument: "Alt text copied to clipboard")
        #endif
    }

    private func toggleReading() {
        guard let tts = textToSpeechService else { return }
        if isReading {
            tts.stopSpeaking()
        } else {
            tts.speak(text: displayContent, messageId: message.id)
        }
    }

    private var accessibilityLabel: String {
        let sender = message.isFromUser ? "You" : "Assistant"
        let timeDescription = message.timestamp.formatted(.dateTime.hour().minute())
        let content = cleanedPlainText(from: displayContent)

        var imageDescription = ""
        if hasImages {
            if hasAltText {
                imageDescription = " Image description: \(combinedAltText)"
            } else {
                imageDescription = " \(imageAttachments.count == 1 ? "Image attached" : "\(imageAttachments.count) images attached")."
            }
        }

        return "\(sender), \(timeDescription). \(content).\(imageDescription)"
    }

    private func cleanedPlainText(from markdown: String) -> String {
        MarkdownUtilities.plainText(from: markdown)
    }

    private var isReading: Bool {
        guard let tts = textToSpeechService else { return false }
        return tts.isPlaying && tts.currentMessageId == message.id
    }
}

/// Applies different VoiceOver strategies for user vs assistant messages.
private struct MessageAccessibilityModifier: ViewModifier {
    let isFromUser: Bool
    let userLabel: String
    let copyAction: () -> Void
    let readAction: () -> Void
    let isReading: Bool

    func body(content: Content) -> some View {
        if isFromUser {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(userLabel)
                .accessibilityAddTraits(.isHeader)
                .accessibilityAction(named: "Copy") { copyAction() }
                .accessibilityAction(named: isReading ? "Stop reading" : "Read aloud") { readAction() }
        } else {
            content
                .accessibilityElement(children: .contain)
        }
    }
}

/// A chat bubble shape with selective corner rounding.
public struct RoundedBubbleShape: Shape {
    public var isFromUser: Bool

    public init(isFromUser: Bool) {
        self.isFromUser = isFromUser
    }

    public func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 20
#if canImport(UIKit)
        var corners: UIRectCorner = [.topLeft, .topRight]
        if isFromUser {
            corners.insert(.bottomLeft)
        } else {
            corners.insert(.bottomRight)
        }
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
#else
        return Path(roundedRect: rect, cornerRadius: radius)
#endif
    }
}
