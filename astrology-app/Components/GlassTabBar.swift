//
//  GlassTabBar.swift
//  astrology-app
//
//  iOS 26 Liquid Glass Tab Bar - 1:1 UnionTabView copy with Black & White
//

import SwiftUI

/// An adaptive tab view that renders a Liquid Glass floating tab bar on iOS 26+
/// with black & white color scheme.
///
/// On iOS 26, Apple's standard `TabView` only supports system-provided tab items.
/// This gives you a beautiful floating glass effect while allowing **any custom SwiftUI view**
/// for each tab—icons, labels, badges, animations, whatever you want.
///
/// On iOS 17-25, falls back to a clean custom tab bar with the same API.
///
/// ```swift
/// enum Tab { case home, chart, profile }
///
/// struct ContentView: View {
///     @State private var tab: Tab = .home
///
///     var body: some View {
///         GlassTabView(selection: $tab, tabs: [.home, .chart, .profile]) {
///             HomeView().glassTab(Tab.home)
///             NatalChartView().glassTab(Tab.chart)
///             SettingsView().glassTab(Tab.profile)
///         } item: { tab, isSelected in
///             TabItemContent(tab: tab, isSelected: isSelected)
///         }
///     }
/// }
/// ```

struct GlassTabView<Tab: Hashable, Content: View, TabItemContent: View>: View {
    @Binding var selection: Tab
    let tabs: [Tab]
    let content: Content
    let tabItemView: (Tab, Bool) -> TabItemContent
    @State private var bottomInsets: CGFloat = 0

    /// Creates an adaptive tab view with custom tab item rendering.
    ///
    /// - Parameters:
    ///   - selection: A binding to currently selected tab.
    ///   - tabs: An array of all tabs in display order.
    ///   - content: A view builder that provides content for each tab. Apply `.glassTab(_:)` to each.
    ///   - item: A view builder closure called for each tab, receiving tab value and whether it's selected.
    init(
        selection: Binding<Tab>,
        tabs: [Tab],
        @ViewBuilder content: () -> Content,
        @ViewBuilder item: @escaping (Tab, Bool) -> TabItemContent
    ) {
        self._selection = selection
        self.tabs = tabs
        self.content = content()
        self.tabItemView = item
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            iOS26Body
        } else {
            legacyBody
        }
    }

    @available(iOS 26.0, *)
    private var iOS26Body: some View {
        TabView(selection: $selection) {
            content
        }
        .safeAreaInset(edge: .bottom) {
            glassTabBar
                .ignoresSafeArea()
                .padding(.horizontal, 20)
                .padding(.bottom, -bottomInsets + 21)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.safeAreaInsets.bottom
                } action: { value in
                    bottomInsets = value
                }
        }
    }

    private var selectedIndex: Int {
        tabs.firstIndex(of: selection) ?? 0
    }

    @available(iOS 26.0, *)
    private var glassTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.element) { index, tab in
                tabItemView(tab, selectedIndex == index)
                    .padding(.vertical, 4)
                    .frame(minWidth: 86)
                    .frame(height: 58)
            }
        }
        .clipShape(Capsule())
        .allowsHitTesting(false)
        .background {
            GeometryReader { geometry in
                InteractiveSegmentedControl(
                    size: geometry.size,
                    barTint: Color.white.opacity(0.1),
                    selectedIndex: Binding(
                        get: { selectedIndex },
                        set: { newIndex in
                            if newIndex < tabs.count {
                                selection = tabs[newIndex]
                            }
                        }
                    ),
                    itemCount: tabs.count
                )
            }
        }
        .padding(4)
        .glassEffect(.regular.interactive(), in: .capsule)
    }

    private var legacyBody: some View {
        TabView(selection: $selection) {
            content
        }
        .safeAreaInset(edge: .bottom) {
            legacyTabBar
                .ignoresSafeArea()
                .padding(.horizontal, 20)
                .padding(.bottom, -bottomInsets + 28)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.safeAreaInsets.bottom
                } action: { value in
                    bottomInsets = value
                }
        }
    }

    private var legacyTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.element) { index, tab in
                tabItemView(tab, selectedIndex == index)
                    .padding(.vertical, 4)
                    .frame(minWidth: 86)
                    .frame(height: 58)
            }
        }
        .clipShape(Capsule())
        .allowsHitTesting(false)
        .padding(4)
    }
}

@MainActor
struct InteractiveSegmentedControl: UIViewRepresentable {
    var size: CGSize
    var barTint: Color
    @Binding var selectedIndex: Int
    var itemCount: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UISegmentedControl {
        let items = (0..<itemCount).map { _ in "" }
        let control = UISegmentedControl(items: items)
        control.selectedSegmentIndex = selectedIndex

        DispatchQueue.main.async {
            for subview in control.subviews {
                if subview is UIImageView && subview != control.subviews.last {
                    subview.alpha = 0
                }
            }
        }

        control.selectedSegmentTintColor = UIColor(barTint)
        control.backgroundColor = .clear

        control.addTarget(
            context.coordinator,
            action: #selector(Coordinator.segmentChanged(_:)),
            for: .valueChanged
        )

        return control
    }

    func updateUIView(_ uiView: UISegmentedControl, context: Context) {
        if uiView.selectedSegmentIndex != selectedIndex {
            uiView.selectedSegmentIndex = selectedIndex
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISegmentedControl, context: Context) -> CGSize? {
        return size
    }

    class Coordinator: NSObject {
        var parent: InteractiveSegmentedControl

        init(parent: InteractiveSegmentedControl) {
            self.parent = parent
        }

        @MainActor @objc func segmentChanged(_ control: UISegmentedControl) {
            parent.selectedIndex = control.selectedSegmentIndex
        }
    }
}

// MARK: - Tab Item Content Component (Black & White)
struct TabItemContent: View {
    let tab: TabItem
    let isSelected: Bool

    init(tab: TabItem, isSelected: Bool) {
        self.tab = tab
        self.isSelected = isSelected
    }

    var body: some View {
        VStack(spacing: 4) {
            // Icon
            ZStack {
                // Glow background when selected
                if isSelected {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 20
                            )
                        )
                        .frame(width: 40, height: 40)
                }

                // Icon circle background
                if isSelected {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.95),
                                    Color.white.opacity(0.85)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                        .shadow(color: Color.white.opacity(0.2), radius: 4, x: 0, y: 2)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 32, height: 32)
                }

                Image(systemName: tab.icon)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .black : AppColors.quaternaryText)
                    .scaleEffect(isSelected ? 1.0 : 0.9)
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)

            // Label
            Text(tab.rawValue)
                .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : AppColors.quaternaryText)
        }
    }
}

// MARK: - Public Extension for marking tab content
extension View {
    /// Marks this view as content for a specific tab.
    ///
    /// Apply this to each tab's content view inside `GlassTabView`:
    ///
    /// ```swift
    /// GlassTabView(selection: $selectedTab, tabs: [.home, .profile]) {
    ///     HomeView().glassTab(.home)
    ///     ProfileView().glassTab(.profile)
    /// } item: { tab, isSelected in
    ///     TabItemContent(tab: tab, isSelected: isSelected)
    /// }
    /// ```
    ///
    /// - Parameter tab: The tab value this content represents.
    @ViewBuilder
    func glassTab<Tab: Hashable>(_ tab: Tab) -> some View {
        if #available(iOS 26.0, *) {
            self
                .toolbarVisibility(.hidden, for: .tabBar)
                .tag(tab)
                .safeAreaInset(edge: .bottom) {
                    Text("")
                        .blendMode(.destinationOver)
                        .frame(height: 55)
                }
        } else {
            self.tag(tab)
        }
    }
}

// MARK: - Preview
#Preview {
    GlassTabView(
        selection: .constant(.home),
        tabs: TabItem.allCases
    ) {
        VStack {
            Text("Home")
                .glassTab(TabItem.home)
            Text("Chart")
                .glassTab(TabItem.chart)
            Text("Profile")
                .glassTab(TabItem.profile)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    } item: { tab, isSelected in
        TabItemContent(tab: tab, isSelected: isSelected)
    }
    .preferredColorScheme(.dark)
}
