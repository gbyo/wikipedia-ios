import Testing
import CoreGraphics
@testable import WMFComponents

/// The column policy is deliberately geometry-only. Each case below names the canvas it
/// describes, but nothing in the policy knows which device produced that canvas — the same
/// width always yields the same layout, whether it comes from an iPad, an iPhone app resized
/// on a Mac or iPad, or the iPhone Duo inner display.
@Suite
struct WMFCardGridColumnsTests {

    // Compact canvases
    private let narrowPhonePortrait = CGSize(width: 320, height: 568)
    private let phonePortrait = CGSize(width: 393, height: 852)
    private let phoneLandscape = CGSize(width: 852, height: 393)
    private let narrowPadSplitView = CGSize(width: 507, height: 1024)

    // Regular-width canvases
    private let duoInnerPortrait = CGSize(width: 768, height: 1024)
    private let duoInnerLandscape = CGSize(width: 1024, height: 768)
    private let padMiniPortrait = CGSize(width: 744, height: 1133)
    private let padPortrait = CGSize(width: 1024, height: 1366)
    private let padLandscape = CGSize(width: 1366, height: 1024)

    private func columns(_ size: CGSize, accessibility: Bool = false) -> Int {
        WMFCardGridColumns.count(for: size, isAccessibilitySize: accessibility)
    }

    @Test
    func narrowCanvasesKeepTheTwoUpCardLayout() {
        #expect(columns(narrowPhonePortrait) == 2)
        #expect(columns(phonePortrait) == 2)
        // A third of an iPad used to get 3 columns off the `.pad` idiom, at ~90pt per card.
        #expect(columns(narrowPadSplitView) == 2)
    }

    @Test
    func wideCanvasesUseTheExtraRoom() {
        #expect(columns(phoneLandscape) == 4)
        #expect(columns(padPortrait) == 4)
        #expect(columns(padLandscape) == 4)
    }

    /// The regression this policy exists for: a `.phone` idiom no longer forces the narrow
    /// phone layout. The same app, on the same device, gets 2 columns folded and 4 unfolded
    /// purely because the canvas changed width.
    @Test
    func regularWidthCanvasesGetTheWideLayoutOnPhoneIdiomToo() {
        #expect(columns(duoInnerPortrait) == 4)
        #expect(columns(duoInnerLandscape) == 4)
        #expect(columns(phonePortrait) == 2)
    }

    @Test
    func narrowRegularWidthCanvasesStepDownRatherThanCrampCards() {
        // iPad mini portrait: a 4th column would leave cards under the readable minimum.
        #expect(columns(padMiniPortrait) == 3)
        #expect(WMFCardGridColumns.cardWidth(forColumns: 4, availableWidth: padMiniPortrait.width) < WMFCardGridColumns.minimumCardWidth)
        #expect(WMFCardGridColumns.cardWidth(forColumns: 3, availableWidth: padMiniPortrait.width) >= WMFCardGridColumns.minimumCardWidth)
    }

    @Test
    func accessibilitySizesCollapseToOneColumn() {
        #expect(columns(padLandscape, accessibility: true) == 1)
        #expect(columns(duoInnerPortrait, accessibility: true) == 1)
        #expect(columns(phonePortrait, accessibility: true) == 1)
    }

    /// Resizing is continuous, so the count has to be monotonic in width — no width may lose
    /// columns to a wider one as a window is dragged or a device is unfolded.
    @Test
    func columnCountNeverDecreasesAsTheCanvasGrows() {
        var previous = 0
        for width in stride(from: CGFloat(200), through: 1600, by: 4) {
            let count = WMFCardGridColumns.count(forAvailableWidth: width, isAccessibilitySize: false)
            #expect(count >= previous)
            #expect(count >= WMFCardGridColumns.minimumColumns)
            #expect(count <= WMFCardGridColumns.maximumColumns)
            previous = count
        }
    }

    /// Every count the policy hands back has to leave cards at or above the readable minimum,
    /// except the two-column floor phones have always used.
    @Test
    func chosenColumnCountsAlwaysLeaveReadableCards() {
        for width in stride(from: CGFloat(200), through: 1600, by: 4) {
            let count = WMFCardGridColumns.count(forAvailableWidth: width, isAccessibilitySize: false)
            guard count > WMFCardGridColumns.minimumColumns else { continue }
            #expect(WMFCardGridColumns.cardWidth(forColumns: count, availableWidth: width) >= WMFCardGridColumns.minimumCardWidth)
        }
    }

    @Test
    func degenerateWidthsFallBackToTheNarrowLayout() {
        #expect(WMFCardGridColumns.count(forAvailableWidth: 0, isAccessibilitySize: false) == 2)
        #expect(WMFCardGridColumns.count(forAvailableWidth: -100, isAccessibilitySize: false) == 2)
        #expect(WMFCardGridColumns.count(forAvailableWidth: .infinity, isAccessibilitySize: false) == 2)
    }
}
