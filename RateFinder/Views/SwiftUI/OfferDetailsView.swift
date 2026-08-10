import SwiftUI

struct OfferDetailsView: View {
    @EnvironmentObject private var store: OfferStore
    @ObservedObject var offer: Offer

    let edit: () -> Void
    let deleted: () -> Void

    @State private var confirmsDelete = false

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: true) {
                VStack(spacing: 14) {
                    mainCard
                    amountsCard
                    termCard
                    actionButtons
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
                .padding(.bottom, 20)
            }

            if confirmsDelete {
                DeleteConfirmation(
                    cancel: { confirmsDelete = false },
                    delete: {
                        store.delete(offer)
                        confirmsDelete = false
                        deleted()
                    }
                )
                .frame(
                    width: UIScreen.main.bounds.width,
                    height: UIScreen.main.bounds.height
                )
                .zIndex(10)
            }
        }
        .background(RFColor.ghostWhite)
    }

    private var mainCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(RFColor.white)

            Text(offer.displayName)
                .font(RFFont.bold(20))
                .foregroundStyle(RFColor.blackRussian)
                .lineLimit(1)
                .frame(maxWidth: 260, alignment: .leading)
                .offset(x: 25, y: 30)

            Button {
                store.toggleFavorite(offer)
            } label: {
                Image(offer.isFav ? "star-big" : "star-big-a")
                    .resizable()
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .offset(x: 302, y: 23)

            Image("Group 1")
                .resizable()
                .frame(width: 310, height: 162)
                .offset(x: 24, y: 95)

            value(RFFormat.money(offer.loan), y: 100)
            value("\(offer.term)", y: 168)
            value(String(format: "%.2f", offer.rate), y: 236)
        }
        .frame(width: 358, height: 277)
    }

    private func value(_ text: String, y: CGFloat) -> some View {
        Text(text)
            .font(RFFont.bold(16))
            .foregroundStyle(RFColor.blackRussian)
            .lineLimit(1)
            .frame(width: 285, alignment: .trailing)
            .offset(x: 24, y: y)
    }

    private var amountsCard: some View {
        ZStack(alignment: .topLeading) {
            Image("Frame 511")
                .resizable()
                .frame(width: 358, height: 224)

            amountValue(RFFormat.money(offer.refund), y: 33, color: RFColor.cornflowerBlue)
            amountValue(RFFormat.money(offer.commission), y: 104, color: RFColor.lightCoral)
            amountValue(RFFormat.money(Double(offer.payment)), y: 175, color: RFColor.blackRussian)
        }
        .frame(width: 358, height: 224)
    }

    private func amountValue(_ text: String, y: CGFloat, color: Color) -> some View {
        Text(text)
            .font(RFFont.bold(16))
            .foregroundStyle(color)
            .frame(width: 310, alignment: .trailing)
            .offset(x: 24, y: y)
    }

    private var termCard: some View {
        ZStack(alignment: .topLeading) {
            Image("term_until")
                .resizable()
                .frame(width: 358, height: 70)

            Text(RFFormat.date(offer.endDate))
                .font(RFFont.bold(16))
                .foregroundStyle(RFColor.blackRussian)
                .frame(width: 310, alignment: .trailing)
                .offset(x: 24, y: 25)
        }
        .frame(width: 358, height: 70)
    }

    private var actionButtons: some View {
        HStack {
            Button { confirmsDelete = true } label: {
                Image("DELETE offer")
                    .resizable()
                    .frame(width: 135, height: 65)
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: edit) {
                Image("Edit offer")
                    .resizable()
                    .frame(width: 135, height: 65)
            }
            .buttonStyle(.plain)
        }
        .frame(width: 358, height: 65)
    }
}

private struct DeleteConfirmation: View {
    let cancel: () -> Void
    let delete: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            ZStack(alignment: .topLeading) {
                Image("delete_Frame")
                    .resizable()
                    .frame(width: 342, height: 207)

                Button(action: cancel) {
                    Image("no")
                        .resizable()
                        .frame(width: 149, height: 70)
                }
                .buttonStyle(.plain)
                .offset(x: 16, y: 110)

                Button(action: delete) {
                    Image("yes")
                        .resizable()
                        .frame(width: 149, height: 70)
                }
                .buttonStyle(.plain)
                .offset(x: 177, y: 110)
            }
            .frame(width: 342, height: 207)
        }
    }
}
