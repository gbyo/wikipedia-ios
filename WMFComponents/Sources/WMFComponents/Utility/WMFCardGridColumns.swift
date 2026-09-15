import CoreGraphics

/// Column counts for card grids, so the interests grid reads as the same experience as the
/// article tabs grid (`WMFArticleTabsViewModel.calculateColumns(for:)` funnels through here too).
///
/// The count is driven purely by how much width the grid actually gets, never by the device
/// family: an iPhone app can be handed a tablet-sized canvas (iPhone Mirroring on Mac, running
/// resizably on iPad, the iPhone Duo inner display), and a `.pad` idiom can be handed a
/// third-of-a-screen Split View canvas. Both used to pick the wrong number of columns.
enum WMFCardGridColumns {

    /// Narrowest a card may get before its title/description stop being readable. Calibrated
    /// from the established iPhone portrait layout, where two columns leave ~174pt per card.
    static let minimumCardWidth: CGFloat = 170

    /// Horizontal gap between columns, matching the grids' own spacing.
    static let columnSpacing: CGFloat = 12

    /// Combined leading + trailing padding around the grid.
    static let horizontalInsets: CGFloat = 32

    /// Cards stay card-sized rather than growing indefinitely, so very wide canvases cap out
    /// where full-screen iPad already does today.
    static let maximumColumns = 4

    /// Even the narrowest canvas keeps the two-up card layout phones have always used.
    static let minimumColumns = 2

    /// - Parameters:
    ///   - availableWidth: the width the grid is actually laid out in, from the container's
    ///     geometry — not the screen's.
    ///   - isAccessibilitySize: scaled-up text needs the full width, so it collapses to one column.
    static func count(forAvailableWidth availableWidth: CGFloat, isAccessibilitySize: Bool) -> Int {
        if isAccessibilitySize {
            return 1
        }

        guard availableWidth.isFinite, availableWidth > 0 else {
            return minimumColumns
        }

        var columns = minimumColumns
        while columns < maximumColumns,
              cardWidth(forColumns: columns + 1, availableWidth: availableWidth) >= minimumCardWidth {
            columns += 1
        }
        return columns
    }

    /// Convenience for callers that hold a container size. Only the width is consulted —
    /// portrait/landscape is not a layout input, since a tall canvas can still be wide.
    static func count(for size: CGSize, isAccessibilitySize: Bool) -> Int {
        count(forAvailableWidth: size.width, isAccessibilitySize: isAccessibilitySize)
    }

    /// Width one card ends up with at a given column count.
    static func cardWidth(forColumns columns: Int, availableWidth: CGFloat) -> CGFloat {
        guard columns > 0 else { return 0 }
        let contentWidth = availableWidth - horizontalInsets - columnSpacing * CGFloat(columns - 1)
        return contentWidth / CGFloat(columns)
    }
}
