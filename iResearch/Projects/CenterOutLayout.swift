//
//  CenterOutLayout.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI

/// A layout that places its first subview in the center, then spreads
/// subsequent subviews outward in a ring pattern: right, left, up, down,
/// then diagonals, filling outward ring by ring.
struct CenterOutLayout: Layout {

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }

        let positions = gridPositions(count: subviews.count)

        // Determine grid bounds to center everything
        let minCol = positions.map(\.col).min() ?? 0
        let maxCol = positions.map(\.col).max() ?? 0
        let minRow = positions.map(\.row).min() ?? 0
        let maxRow = positions.map(\.row).max() ?? 0

        let colSpan = CGFloat(maxCol - minCol + 1)
        let rowSpan = CGFloat(maxRow - minRow + 1)

        let spacing: CGFloat = 12
        let maxCellSize: CGFloat = 140
        let cellWidth = (bounds.width - spacing * (colSpan - 1)) / colSpan
        let cellHeight = (bounds.height - spacing * (rowSpan - 1)) / rowSpan
        let cellSize = min(cellWidth, cellHeight, maxCellSize)


        let totalWidth = cellSize * colSpan + spacing * (colSpan - 1)
        let totalHeight = cellSize * rowSpan + spacing * (rowSpan - 1)
        let originX = bounds.midX - totalWidth / 2
        let originY = bounds.midY - totalHeight / 2

        for (index, subview) in subviews.enumerated() {
            let pos = positions[index]
            let x = originX + CGFloat(pos.col - minCol) * (cellSize + spacing) + cellSize / 2
            let y = originY + CGFloat(pos.row - minRow) * (cellSize + spacing) + cellSize / 2

            subview.place(
                at: CGPoint(x: x, y: y),
                anchor: .center,
                proposal: ProposedViewSize(width: cellSize, height: cellSize)
            )
        }
    }

    /// Generates (col, row) grid coordinates starting at center (0,0),
    /// then spiraling outward: right, left, up, down, filling ring by ring.
    private func gridPositions(count: Int) -> [(col: Int, row: Int)] {
        var positions: [(col: Int, row: Int)] = [(0, 0)]
        guard count > 1 else { return positions }

        var ring = 1
        while positions.count < count {
            // Order within each ring: right, left, up, down, then fill corners
            let candidates = ringCells(ring: ring)
            for cell in candidates {
                if positions.count >= count { break }
                positions.append(cell)
            }
            ring += 1
        }

        return positions
    }

    /// Returns cells for a given ring, ordered right, left, up, down, then remaining.
    private func ringCells(ring: Int) -> [(col: Int, row: Int)] {
        var primary: [(col: Int, row: Int)] = [
            (ring, 0),   // right
            (-ring, 0),  // left
            (0, -ring),  // up
            (0, ring)    // down
        ]

        // Remaining cells in this ring (the square perimeter), excluding primaries
        var rest: [(col: Int, row: Int)] = []
        for c in -ring...ring {
            for r in -ring...ring {
                let isPerimeter = abs(c) == ring || abs(r) == ring
                guard isPerimeter else { continue }
                let isPrimary = primary.contains { $0.col == c && $0.row == r }
                if !isPrimary {
                    rest.append((c, r))
                }
            }
        }

        // Sort the rest for a reasonably natural fill order (by angle)
        rest.sort { a, b in
            let angleA = atan2(Double(a.row), Double(a.col))
            let angleB = atan2(Double(b.row), Double(b.col))
            return angleA < angleB
        }

        primary.append(contentsOf: rest)
        return primary
    }
}
