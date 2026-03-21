//
//  MarkdownTextView.swift
//  SwiftUIChat
//
//  Lightweight inline markdown renderer using platform-native text views.
//  iOS uses a UITextView wrapper with Dynamic Type scaling.
//  macOS uses native SwiftUI Text with AttributedString.
//
//  Copyright (c) 2025 Techopolis LLC. All rights reserved.
//

import SwiftUI

#if canImport(AppKit)
import AppKit
#endif

#if canImport(UIKit)
import UIKit
#endif

public struct MarkdownTextView: View {
    public let attributedString: AttributedString
    public let textColor: Color
    public let baseFontSize: CGFloat
    public let textAlignment: TextAlignment

    public init(
        attributedString: AttributedString,
        textColor: Color,
        baseFontSize: CGFloat,
        textAlignment: TextAlignment = .leading
    ) {
        self.attributedString = attributedString
        self.textColor = textColor
        self.baseFontSize = baseFontSize
        self.textAlignment = textAlignment
    }

    public var body: some View {
        platformView
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var platformView: some View {
#if os(iOS) || os(tvOS)
        MarkdownUIKitTextView(
            attributedString: attributedString,
            textColor: UIColor(textColor),
            baseFontSize: baseFontSize,
            textAlignment: textAlignment.nsTextAlignment
        )
#else
        Text(attributedString)
            .foregroundColor(textColor)
            .font(.system(size: baseFontSize))
            .multilineTextAlignment(textAlignment)
            .textSelection(.enabled)
#endif
    }
}

#if os(iOS) || os(tvOS)
private struct MarkdownUIKitTextView: UIViewRepresentable {
    let attributedString: AttributedString
    let textColor: UIColor
    let baseFontSize: CGFloat
    let textAlignment: NSTextAlignment

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = MarkdownUITextView()
        textView.backgroundColor = UIColor.clear
        textView.isEditable = false
        textView.isSelectable = true
        textView.isScrollEnabled = false
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.adjustsFontForContentSizeCategory = true
        textView.textAlignment = textAlignment
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        let inputHash = attributedString.characters.count
        let colorChanged = context.coordinator.lastTextColor != textColor
        if context.coordinator.lastContentLength == inputHash,
           context.coordinator.lastCharacterSample == attributedString.description.hashValue,
           !colorChanged {
            return
        }
        context.coordinator.lastContentLength = inputHash
        context.coordinator.lastCharacterSample = attributedString.description.hashValue
        context.coordinator.lastTextColor = textColor

        uiView.attributedText = makeNSAttributedString()
        uiView.textColor = textColor
        uiView.textAlignment = textAlignment
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let proposedWidth = proposal.width ?? .greatestFiniteMagnitude
        let fittingSize = CGSize(width: proposedWidth > 0 ? proposedWidth : .greatestFiniteMagnitude,
                                 height: .greatestFiniteMagnitude)
        let result = uiView.sizeThatFits(fittingSize)
        let finalWidth = min(result.width, proposedWidth)
        return CGSize(width: finalWidth, height: ceil(result.height))
    }

    private func makeNSAttributedString() -> NSAttributedString {
        let mutable = NSMutableAttributedString(
            attributedString: NSAttributedString(attributedString)
        )
        let range = NSRange(location: 0, length: mutable.length)
        let baseFont = UIFont.systemFont(ofSize: baseFontSize)
        let metrics = UIFontMetrics(forTextStyle: .body)
        mutable.beginEditing()
        mutable.enumerateAttribute(.font, in: range) { value, subrange, _ in
            if let existingFont = value as? UIFont {
                let scaled = metrics.scaledFont(for: existingFont)
                mutable.addAttribute(.font, value: scaled, range: subrange)
            } else {
                let scaledBase = metrics.scaledFont(for: baseFont)
                mutable.addAttribute(.font, value: scaledBase, range: subrange)
            }
        }
        mutable.addAttribute(.foregroundColor, value: textColor, range: range)
        mutable.endEditing()
        return mutable
    }

    final class Coordinator {
        var lastContentLength: Int = -1
        var lastCharacterSample: Int = 0
        var lastTextColor: UIColor?
    }
}

private final class MarkdownUITextView: UITextView {
    private var lastIntrinsicHeight: CGFloat = 0

    override var contentSize: CGSize {
        didSet {
            let newHeight = ceil(contentSize.height)
            if abs(newHeight - lastIntrinsicHeight) >= 1 {
                lastIntrinsicHeight = newHeight
                invalidateIntrinsicContentSize()
            }
        }
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: ceil(contentSize.height))
    }
}
#endif

extension TextAlignment {
    var nsTextAlignment: NSTextAlignment {
        switch self {
        case .leading:
            return .left
        case .trailing:
            return .right
        case .center:
            return .center
        }
    }
}
