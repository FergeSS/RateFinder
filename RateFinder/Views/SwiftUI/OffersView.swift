import SwiftUI

struct OffersView: View {
    @EnvironmentObject private var store: OfferStore
    @State private var selectedSort: OfferSort = .rate
    @State private var ascending = false

    let add: () -> Void
    let details: (Offer) -> Void

    var body: some View {
        VStack(spacing: 0) {
            SortControls(
                selected: selectedSort,
                ascending: ascending,
                choose: { sort in
                    selectedSort = sort
                    store.setSort(sort)
                },
                reverse: {
                    ascending.toggle()
                    store.setAscending(ascending)
                }
            )
            .frame(width: 358, alignment: .leading)
            .padding(.top, 26)

            ScrollView(showsIndicators: true) {
                LazyVStack(spacing: 20) {
                    ForEach(store.offers) { offer in
                        Button { details(offer) } label: {
                            OfferCard(offer: offer)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 20)
            .frame(maxWidth: 358)

            Button(action: add) {
                Image("add")
                    .resizable()
                    .frame(width: 358, height: 70)
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RFColor.ghostWhite)
        .onAppear {
            store.setSort(selectedSort)
            store.setAscending(ascending)
        }
    }
}

private struct SortControls: View {
    let selected: OfferSort
    let ascending: Bool
    let choose: (OfferSort) -> Void
    let reverse: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 5) {
                    sortButton(.rate)
                    sortButton(.loan)
                    sortButton(.term)
                }
                HStack(spacing: 5) {
                    sortButton(.commission)
                    sortButton(.payment)
                    sortButton(.name)
                }
            }
            .frame(width: 312, alignment: .leading)

            Button(action: reverse) {
                Image(ascending ? "button-filter_up" : "button-filter")
                    .resizable()
                    .frame(width: 46, height: 50)
            }
            .buttonStyle(.plain)
        }
        .frame(width: 363, height: 109, alignment: .topLeading)
    }

    private func sortButton(_ sort: OfferSort) -> some View {
        Button { choose(sort) } label: {
            Image(selected == sort ? sort.selectedImageName : sort.imageName)
                .resizable()
                .frame(width: sort.size.width, height: sort.size.height)
        }
        .buttonStyle(.plain)
    }
}

struct OfferCard: View {
    @ObservedObject var offer: Offer

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(RFColor.white)

            Text(offer.displayName)
                .font(RFFont.bold(20))
                .foregroundStyle(RFColor.blackRussian)
                .lineLimit(1)
                .frame(maxWidth: 240, alignment: .leading)
                .offset(x: 20, y: 20)

            if offer.isRem {
                Image("notification")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .offset(x: 268, y: 15)
            }

            if offer.isFav {
                Image("star")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .offset(x: 306, y: 15)
            }

            cardValue(
                icon: "icon-loan amount",
                text: "Loan amount\n$\(offer.loan)",
                x: 20,
                y: 76,
                lines: 2
            )
            cardValue(
                icon: "icon-Refund amount",
                text: "Refund amount\n$\(offer.refund)",
                x: 20,
                y: 134,
                lines: 2
            )
            cardValue(
                icon: "icon-rate",
                text: RFFormat.rate(offer.rate),
                x: 220,
                y: 76,
                lines: 1
            )
            cardValue(
                icon: "icon-date",
                text: "\(offer.term) days",
                x: 220,
                y: 134,
                lines: 1
            )
        }
        .frame(width: 358, height: 179)
    }

    private func cardValue(icon: String, text: String, x: CGFloat, y: CGFloat, lines: Int) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(icon)
                .resizable()
                .frame(width: 20, height: 20)
            Text(text)
                .font(RFFont.regular(14))
                .foregroundStyle(RFColor.tuna)
                .lineLimit(lines)
                .fixedSize(horizontal: true, vertical: true)
        }
        .offset(x: x, y: y)
    }
}

struct FavoritesView: View {
    @EnvironmentObject private var store: OfferStore

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(store.favorites) { offer in
                    OfferCard(offer: offer)
                }
            }
            .padding(.top, 55)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RFColor.ghostWhite)
        .onAppear { store.refresh() }
    }
}
