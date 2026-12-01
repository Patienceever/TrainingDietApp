//
//  FoodLibraryView.swift
//  食物资料库：按分类筛选 + 搜索 + 自定义食物入口；自建食物可删除。
//

import SwiftUI
import SwiftData

struct FoodLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodItem.name) private var foods: [FoodItem]
    @State private var vm = FoodLibraryViewModel()
    @State private var showAddCustom = false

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
                                row(food)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if food.isCustom {
                                            Button("删除", role: .destructive) { delete(food) }
                                        }
                                    }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .overlay {
                    if grouped.isEmpty {
                        ContentUnavailableView("没有匹配的食物", systemImage: "magnifyingglass",
                                               description: Text("试试清除筛选，或点右上角「+」自定义食物"))
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "搜索食物")
            .navigationTitle("食物库")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddCustom = true
                    } label: {
                        Label("自定义食物", systemImage: "plus.circle")
                    }
                }
            }
            .sheet(isPresented: $showAddCustom) {
                AddCustomFoodView()
            }
        }
    }

    // MARK: - 行
    private func row(_ food: FoodItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(food.name)
                    if food.isCustom {
                        Text("自建")
                            .font(.caption2)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color.secondary.opacity(0.15), in: Capsule())
                            .foregroundStyle(.secondary)
                    }
                }
                Text("\(Int(food.caloriesPer100g)) 千卡 · 蛋白 \(food.proteinPer100g.formatted(.number.precision(.fractionLength(0...1))))g · 碳水 \(food.carbsPer100g.formatted(.number.precision(.fractionLength(0...1))))g · 脂肪 \(food.fatPer100g.formatted(.number.precision(.fractionLength(0...1))))g / 100g")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            RatingStars(rating: food.rating)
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

    // MARK: - 删除自建食物
    private func delete(_ food: FoodItem) {
        context.delete(food)
        try? context.save()
    }
}

#Preview {
    FoodLibraryView()
        .modelContainer(for: [FoodItem.self])
}

