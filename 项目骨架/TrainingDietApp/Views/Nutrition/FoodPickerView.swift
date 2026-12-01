//
//  FoodPickerView.swift
//  食物选择器：按分类筛选 + 搜索，点选后回传 FoodItem（用于 AddFoodEntryView）。
//

import SwiftUI
import SwiftData

struct FoodPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \FoodItem.name) private var foods: [FoodItem]
    @State private var vm = FoodLibraryViewModel()
    let onSelect: (FoodItem) -> Void

    private var grouped: [(key: String, value: [FoodItem])] {
        let filtered = vm.filtered(foods)
        let groups = Dictionary(grouping: filtered, by: { $0.category })
        let order = FoodItem.categories
        return groups.sorted { a, b in
            let ia = order.firstIndex(of: a.key) ?? order.count
            let ib = order.firstIndex(of: b.key) ?? order.count
            return ia < ib
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryBar
                Divider()
                List {
                    ForEach(grouped, id: \.key) { group in
                        Section(group.key) {
                            ForEach(group.value) { food in
                                Button {
                                    onSelect(food)
                                    dismiss()
                                } label: {
                                    pickerRow(food)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .overlay {
                    if grouped.isEmpty {
                        ContentUnavailableView("没有匹配的食物", systemImage: "magnifyingglass",
                                               description: Text("试试清除分类筛选，或搜索其他关键词"))
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "搜索食物")
            .navigationTitle("选择食物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }

    private func pickerRow(_ food: FoodItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                Text(food.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                RatingStars(rating: food.rating)
                Text("\(Int(food.caloriesPer100g)) 千卡/100g")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - 分类筛选栏
    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip("全部分类", isSelected: vm.selectedCategory == nil) {
                    vm.selectedCategory = nil
                }
                ForEach(FoodItem.categories, id: \.self) { c in
                    filterChip(c, isSelected: vm.selectedCategory == c) {
                        vm.selectedCategory = c
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 6)
    }

    private func filterChip(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground),
                            in: Capsule())
                .foregroundStyle(isSelected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    FoodPickerView { _ in }
        .modelContainer(for: [FoodItem.self])
}

