import SwiftUI

/// Lays the parts of a reply out like words in a sentence.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    /// A piece wider than the row wraps its text. It used to push the whole screen sideways.
    private func fitted(_ view: LayoutSubview, within width: CGFloat) -> CGSize {
        let natural = view.sizeThatFits(.unspecified)
        guard natural.width > width else { return natural }
        return view.sizeThatFits(ProposedViewSize(width: width, height: nil))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, maxRowHeight: CGFloat = 0, maxWidth: CGFloat = 0
        for sv in subviews {
            let size = fitted(sv, within: width)
            if x + size.width > width && x > 0 {
                y += maxRowHeight + spacing
                x = 0
                maxRowHeight = 0
            }
            x += size.width + spacing
            maxRowHeight = max(maxRowHeight, size.height)
            maxWidth = max(maxWidth, x - spacing)
        }
        return CGSize(width: maxWidth, height: y + maxRowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var maxRowHeight: CGFloat = 0
        for sv in subviews {
            let size = fitted(sv, within: width)
            if x + size.width > bounds.minX + width && x > bounds.minX {
                y += maxRowHeight + spacing
                x = bounds.minX
                maxRowHeight = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            maxRowHeight = max(maxRowHeight, size.height)
        }
    }
}
