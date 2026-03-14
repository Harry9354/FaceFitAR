//
//  FilterSelectorView.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI

struct FilterSelectorView: View {

    private let filters = ["rose_crown", "dog_ears", "sunglass"]

    @Binding var selected: String?

    var body: some View {

        ScrollView(.horizontal, showsIndicators: false) {

            HStack(spacing: 16) {

                let noneSelected = (selected == nil)
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.white.opacity(0.15))
                    Image(systemName: "nosign")
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(width: 64, height: 64)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(noneSelected ? Color.accentColor : Color.clear, lineWidth: 3)
                )
                .shadow(radius: noneSelected ? 6 : 0)
                .onTapGesture { selected = nil }

                ForEach(filters, id: \.self) { filter in

                    let isSelected = selected == filter

                    Image(filter)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 3)
                        )
                        .shadow(radius: isSelected ? 6 : 0)
                        .onTapGesture {
                            selected = filter
                        }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    StatefulPreviewWrapper<String?>("rose_crown") { binding in
        FilterSelectorView(selected: binding)
    }
}

