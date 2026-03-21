//
//  AttachmentViews.swift
//  SwiftUIChat
//
//  Attachment display components for message bubbles — image galleries,
//  file cards, and large image previews with alt text support.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import SwiftUI
import UniformTypeIdentifiers

#if canImport(AppKit)
import AppKit
#endif

#if canImport(UIKit)
import UIKit
#endif

/// Displays attachments within a sent message — images at large size,
/// non-image files in a grid layout.
public struct MessageAttachmentGallery<Attachment: AttachmentDisplayable>: View {
    public let attachments: [Attachment]
    public let isTrailing: Bool

    private let maxGalleryWidth: CGFloat = 480

    private var imageAttachments: [Attachment] {
        attachments.filter { $0.isImage }
    }

    private var nonImageAttachments: [Attachment] {
        attachments.filter { !$0.isImage }
    }

    private var columns: [GridItem] { [GridItem(.adaptive(minimum: 150), spacing: 12, alignment: .leading)] }

    public init(attachments: [Attachment], isTrailing: Bool) {
        self.attachments = attachments
        self.isTrailing = isTrailing
    }

    public var body: some View {
        VStack(alignment: isTrailing ? .trailing : .leading, spacing: 12) {
            if !imageAttachments.isEmpty {
                ForEach(imageAttachments, id: \.id) { attachment in
                    LargeImageAttachmentView(attachment: attachment, maxWidth: maxGalleryWidth)
                }
            }

            if !nonImageAttachments.isEmpty {
                LazyVGrid(columns: columns, alignment: isTrailing ? .trailing : .leading, spacing: 12) {
                    ForEach(nonImageAttachments, id: \.id) { attachment in
                        MessageAttachmentCard(attachment: attachment)
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
            }
        }
    }
}

/// Displays an image attachment at large size with optional alt text below.
public struct LargeImageAttachmentView<Attachment: AttachmentDisplayable>: View {
    public let attachment: Attachment
    public let maxWidth: CGFloat

    @State private var isAltTextExpanded: Bool = false

    private var hasAltText: Bool {
        if let altText = attachment.altText, !altText.isEmpty {
            return true
        }
        return false
    }

    public init(attachment: Attachment, maxWidth: CGFloat) {
        self.attachment = attachment
        self.maxWidth = maxWidth
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { openAttachment() } label: {
                imagePreview
                    .frame(maxWidth: maxWidth, maxHeight: 400)
                    .cornerRadius(12)
            }
            .buttonStyle(.plain)

            if hasAltText, let altText = attachment.altText {
                altTextView(altText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(attachment.altText ?? "Generated image")
        .accessibilityHint("Double-tap to open the image. Use actions for more options.")
        .accessibilityAddTraits(.isImage)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { openAttachment() }
        .accessibilityAction(named: "Copy Image") { copyImageToClipboard() }
        .accessibilityAction(named: "Copy Alt Text") { copyAltText() }
    }

    @ViewBuilder
    private func altTextView(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "text.below.photo")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text(text)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(isAltTextExpanded ? nil : 2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }

            if text.count > 100 {
                Button(action: { isAltTextExpanded.toggle() }) {
                    Text(isAltTextExpanded ? "Show less" : "Show more")
                        .font(.caption2)
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.platformControlBackground.opacity(0.5))
        .cornerRadius(8)
        .frame(maxWidth: maxWidth)
    }

    @ViewBuilder
    private var imagePreview: some View {
        if let image = attachment.previewImage {
            Image(platformImage: image)
                .resizable()
                .scaledToFill()
        } else {
            Image(systemName: "photo")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.platformControlBackground)
        }
    }

    private func openAttachment() {
        guard let url = attachment.storedFileURL else { return }
        #if canImport(AppKit)
        NSWorkspace.shared.open(url)
        #elseif canImport(UIKit)
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        #endif
    }

    private func copyImageToClipboard() {
        #if canImport(UIKit)
        guard let url = attachment.storedFileURL,
              let image = UIImage(contentsOfFile: url.path) else { return }
        UIPasteboard.general.image = image
        UIAccessibility.post(notification: .announcement, argument: "Image copied to clipboard")
        #elseif canImport(AppKit)
        guard let url = attachment.storedFileURL,
              let image = NSImage(contentsOf: url) else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([image])
        NSAccessibility.post(
            element: NSApp!,
            notification: .announcementRequested,
            userInfo: [
                .announcement: "Image copied to clipboard",
                .priority: NSAccessibilityPriorityLevel.medium.rawValue
            ]
        )
        #endif
    }

    private func copyAltText() {
        guard let altText = attachment.altText, !altText.isEmpty else { return }
        #if canImport(AppKit)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(altText, forType: .string)
        NSAccessibility.post(
            element: NSApp!,
            notification: .announcementRequested,
            userInfo: [
                .announcement: "Alt text copied to clipboard",
                .priority: NSAccessibilityPriorityLevel.medium.rawValue
            ]
        )
        #elseif canImport(UIKit)
        UIPasteboard.general.string = altText
        UIAccessibility.post(notification: .announcement, argument: "Alt text copied to clipboard")
        #endif
    }
}

/// A compact card for non-image file attachments.
public struct MessageAttachmentCard<Attachment: AttachmentDisplayable>: View {
    public let attachment: Attachment

    public init(attachment: Attachment) {
        self.attachment = attachment
    }

    public var body: some View {
        Button { openAttachment() } label: {
            VStack(alignment: .leading, spacing: 6) {
                attachmentPreview
                Text(attachment.filename).font(.caption).foregroundColor(.primary).lineLimit(1)
                Text(attachment.fileSizeDescription).font(.caption2).foregroundColor(.secondary)
            }
            .padding(8)
            .frame(width: 150, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.platformWindowBackground.opacity(0.9)))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.platformSeparator.opacity(0.2), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Attachment \(attachment.filename), \(attachment.fileSizeDescription)")
        .accessibilityHint("Opens the attachment")
    }

    @ViewBuilder
    private var attachmentPreview: some View {
        if let image = attachment.previewImage {
            Image(platformImage: image)
                .resizable()
                .scaledToFill()
                .frame(height: 110)
                .frame(maxWidth: .infinity)
                .clipped()
                .cornerRadius(8)
        } else {
            Image(platformImage: attachment.displayIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 68, height: 68)
                .frame(maxWidth: .infinity, minHeight: 110)
                .padding(.vertical, 8)
        }
    }

    private func openAttachment() {
        guard let url = attachment.storedFileURL else { return }
        #if canImport(AppKit)
        NSWorkspace.shared.open(url)
        #elseif canImport(UIKit)
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        #endif
    }
}
