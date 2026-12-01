//
//  RatingStarsView.swift
//  推荐指数 1-5 星展示（饮食模块各处复用）。
//

import SwiftUI

struct RatingStars: View {
    let rating: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= rating ? "star.fill" : "star")
                    .font(.caption2)
                    .foregroundStyle(i <= rating ? Color.yellow : Color.secondary)
            }
        }
    }
}

#Preview {
    RatingStars(rating: 4)
}

