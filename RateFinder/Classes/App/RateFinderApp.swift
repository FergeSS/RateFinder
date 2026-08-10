import SwiftUI
import UserNotifications

@main
struct RateFinderApp: App {
    @StateObject private var store = OfferStore()

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}

private enum RootScreen {
    case tabs
    case add
    case details(Offer)
    case edit(Offer)
    case policy
}

private enum AppTab: Int {
    case offers
    case calculator
    case favorites

    var title: String {
        switch self {
        case .offers: "RATE FINDER"
        case .calculator: "CALCULATOR"
        case .favorites: "FAVORITES"
        }
    }

    var icon: String {
        switch self {
        case .offers: "icon-home"
        case .calculator: "icon-calculator"
        case .favorites: "icon-favorite"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: OfferStore
    @State private var tab: AppTab = .offers
    @State private var screen: RootScreen = .tabs
    @State private var menuVisible = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .trailing) {
                VStack(spacing: 0) {
                    AppHeader(
                        title: title,
                        showsBack: showsBack,
                        showsMenu: showsMenu,
                        back: goBack,
                        menu: { withAnimation(.easeInOut(duration: 0.3)) { menuVisible.toggle() } }
                    )
                    .padding(.top, proxy.safeAreaInsets.top)
                    .background(RFColor.darkBlue)

                    content

                    if showsTabBar {
                        AppTabBar(selection: tab) { selected in
                            tab = selected
                            screen = .tabs
                            store.refresh()
                        }
                        .padding(.bottom, proxy.safeAreaInsets.bottom)
                        .background(RFColor.white)
                    }
                }
                .ignoresSafeArea()

                if menuVisible {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) { menuVisible = false }
                        }
                        .transition(.opacity)

                    SideMenu(
                        safeTop: proxy.safeAreaInsets.top,
                        select: selectMenuItem,
                        close: { withAnimation(.easeInOut(duration: 0.3)) { menuVisible = false } }
                    )
                    .frame(width: proxy.size.width * 0.6)
                    .transition(.move(edge: .trailing))
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(RFColor.ghostWhite)
    }

    @ViewBuilder
    private var content: some View {
        switch screen {
        case .tabs:
            switch tab {
            case .offers:
                OffersView(
                    add: { screen = .add },
                    details: { screen = .details($0) }
                )
            case .calculator:
                CalculatorView()
            case .favorites:
                FavoritesView()
            }
        case .add:
            OfferFormView(mode: .add, done: { })
        case let .details(offer):
            OfferDetailsView(
                offer: offer,
                edit: { screen = .edit(offer) },
                deleted: {
                    tab = .offers
                    screen = .tabs
                }
            )
        case let .edit(offer):
            OfferFormView(mode: .edit(offer), done: { screen = .details(offer) })
        case .policy:
            PolicyView()
        }
    }

    private var title: String {
        switch screen {
        case .tabs: tab.title
        case .add: "ADD OFFER"
        case .details: "VIEW OFFER"
        case .edit: "EDIT OFFER"
        case .policy: "Privacy Policy"
        }
    }

    private var showsBack: Bool {
        switch screen {
        case .tabs: false
        default: true
        }
    }

    private var showsMenu: Bool {
        if case .policy = screen { return false }
        return true
    }

    private var showsTabBar: Bool {
        if case .policy = screen { return false }
        return true
    }

    private func goBack() {
        switch screen {
        case .edit(let offer): screen = .details(offer)
        case .add, .details: screen = .tabs
        case .policy: screen = .tabs
        case .tabs: break
        }
        store.refresh()
    }

    private func selectMenuItem(_ index: Int) {
        withAnimation(.easeInOut(duration: 0.3)) { menuVisible = false }
        switch index {
        case 0:
            tab = .offers
            screen = .tabs
        case 1:
            tab = .calculator
            screen = .tabs
        case 2:
            tab = .favorites
            screen = .tabs
        case 3:
            screen = .policy
        default:
            break
        }
        store.refresh()
    }
}

private struct AppHeader: View {
    let title: String
    let showsBack: Bool
    let showsMenu: Bool
    let back: () -> Void
    let menu: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .font(RFFont.bold(20))
                .foregroundStyle(showsMenu ? RFColor.cornflowerBlue : RFColor.white)
                .lineLimit(1)

            HStack {
                if showsBack {
                    Button(action: back) {
                        Image("back")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 14)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                if showsMenu {
                    Button(action: menu) {
                        Image("icon-menu")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 32, height: 32)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 44)
    }
}

private struct AppTabBar: View {
    let selection: AppTab
    let select: (AppTab) -> Void

    var body: some View {
        HStack {
            tabButton(.offers)
            Spacer()
            tabButton(.calculator)
            Spacer()
            tabButton(.favorites)
        }
        .padding(.horizontal, 54)
        .frame(height: 49)
        .background(RFColor.white)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        Button { select(tab) } label: {
            Image(tab.icon)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(selection == tab ? RFColor.darkBlue : RFColor.echoBlue)
                .frame(width: 28, height: 28)
                .frame(width: 54, height: 49)
        }
        .buttonStyle(.plain)
    }
}

private struct SideMenu: View {
    let safeTop: CGFloat
    let select: (Int) -> Void
    let close: () -> Void

    private let items = ["Current offers", "Calculator", "Favorites", "Privacy policy"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                Button(action: close) {
                    Image("icon-menu-close")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 25)
            }
            .padding(.top, safeTop + 28)
            .padding(.bottom, 4)

            ForEach(items.indices, id: \.self) { index in
                Button { select(index) } label: {
                    Text(items[index])
                        .font(RFFont.regular(18))
                        .foregroundStyle(RFColor.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 44)
                        .padding(.horizontal, 16)
                }
                .buttonStyle(MenuButtonStyle())
            }

            Spacer()
        }
        .frame(maxHeight: .infinity)
        .background(RFColor.menuBackground)
        .ignoresSafeArea()
    }
}

private struct MenuButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(configuration.isPressed ? RFColor.cornflowerBlue : RFColor.white)
    }
}
