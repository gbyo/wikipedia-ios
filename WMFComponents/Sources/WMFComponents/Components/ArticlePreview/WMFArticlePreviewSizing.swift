import CoreGraphics
import SwiftUI

/// How wide an article context-menu preview should be.
///
/// A context menu preview is laid out by UIKit against the menu's own container, which proposes
/// no useful width of its own, so the preview has to be given one. It takes that width from the
/// row or grid that presented it — the space the app actually occupies — rather than from the
/// screen, which says nothing about the current scene when the app is mirrored, resized on iPad,
/// or on the iPhone Duo inner display.
enum WMFArticlePreviewSizing {

    /// Combined leading + trailing inset the preview leaves against its container, preserving the
    /// near-full-width look the preview has always had on iPhone.
    static let horizontalInset: CGFloat = 32

    /// Previews stop growing past the widest iPhone layout. Without this a wide canvas would
    /// stretch a card-shaped preview (and, since the height is derived from the width, blow up
    /// its height too).
    static let maximumWidth: CGFloat = 420

    /// Floor for very narrow canvases so the preview stays legible.
    static let minimumWidth: CGFloat = 240

    static func width(forAvailableWidth availableWidth: CGFloat) -> CGFloat {
        guard availableWidth.isFinite, availableWidth > 0 else {
            return maximumWidth
        }
        return min(max(availableWidth - horizontalInset, minimumWidth), maximumWidth)
    }
}

extension View {

    /// Reports the width this view is laid out in, and again whenever it changes, so callers can
    /// hand a scene-correct width to content UIKit sizes outside the normal layout pass (context
    /// menu previews). Mirrors the geometry-reporting pattern already used for share sheet anchors.
    func wmfOnWidthChange(_ onChange: @escaping (CGFloat) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear { onChange(geometry.size.width) }
                    .onChange(of: geometry.size.width) { _, newWidth in onChange(newWidth) }
            }
            .allowsHitTesting(false)
        )
    }
}
