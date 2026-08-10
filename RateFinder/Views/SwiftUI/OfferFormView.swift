import SwiftUI
import UIKit
import UserNotifications

enum OfferFormMode {
    case add
    case edit(Offer)
}

struct OfferFormView: View {
    @EnvironmentObject private var store: OfferStore

    let mode: OfferFormMode
    let done: () -> Void

    @State private var name = ""
    @State private var loan = ""
    @State private var term = ""
    @State private var rate = ""
    @State private var refund = ""
    @State private var isReminder = false
    @State private var didLoad = false

    var body: some View {
        ScrollView(showsIndicators: true) {
            VStack(spacing: 20) {
                formCard

                ZStack(alignment: .trailing) {
                    Image("reminder")
                        .resizable()
                        .frame(width: 358, height: 80)

                    Toggle("", isOn: $isReminder)
                        .labelsHidden()
                        .tint(RFColor.pastelGreen)
                        .padding(.trailing, 28)
                }
                .frame(width: 358, height: 80)

                Button(action: save) {
                    Image("save")
                        .resizable()
                        .frame(width: 358, height: 70)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 10)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity)
        }
        .background(RFColor.ghostWhite)
        .dismissKeyboardOnTap()
        .onAppear(perform: loadOfferOnce)
    }

    private var formCard: some View {
        VStack(spacing: 18) {
            FormField(title: "Name", text: $name, kind: .text, limit: 16)
            FormField(title: "Loan amount, $", text: $loan, kind: .integer, limit: 9)
            FormField(title: "Term", text: $term, kind: .integer, limit: 9)
            FormField(title: "Rate per day", text: $rate, kind: .decimal, limit: 9)
            FormField(title: "Refund amount, $", text: $refund, kind: .integer, limit: 9)
        }
        .padding(.top, 25)
        .frame(width: 358, height: 456, alignment: .top)
        .background(RFColor.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func loadOfferOnce() {
        guard !didLoad else { return }
        didLoad = true
        guard case let .edit(offer) = mode else { return }
        name = offer.displayName
        loan = String(offer.loan)
        term = String(offer.term)
        rate = String(format: "%.2f", offer.rate)
        refund = String(offer.refund)
        isReminder = offer.isRem
    }

    private func save() {
        let cleanName = name.normalizedSpaces
        let cleanLoan = loan.normalizedSpaces
        let cleanTerm = term.normalizedSpaces
        let cleanRate = rate.normalizedSpaces
        let cleanRefund = refund.normalizedSpaces

        guard
            !cleanName.isEmpty,
            cleanName.containsLetter,
            let loanValue = Int64(cleanLoan), loanValue >= 0,
            let termValue = Int64(cleanTerm), termValue >= 0,
            let rateValue = Float(cleanRate), rateValue >= 0,
            let refundValue = Int64(cleanRefund), refundValue >= 0
        else { return }

        name = cleanName
        loan = cleanLoan
        term = cleanTerm
        rate = cleanRate
        refund = cleanRefund

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else {
                    isReminder = false
                    if let settings = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settings)
                    }
                    return
                }

                switch mode {
                case .add:
                    store.add(
                        isReminder: isReminder,
                        loan: loanValue,
                        name: cleanName,
                        rate: rateValue,
                        refund: refundValue,
                        term: termValue
                    )
                    name = ""
                    loan = ""
                    term = ""
                    rate = ""
                    refund = ""
                case let .edit(offer):
                    store.update(
                        offer,
                        isReminder: isReminder,
                        loan: loanValue,
                        name: cleanName,
                        rate: rateValue,
                        refund: refundValue,
                        term: termValue
                    )
                }
            }
        }
    }
}

private enum FormFieldKind {
    case text
    case integer
    case decimal
}

private struct FormField: View {
    let title: String
    @Binding var text: String
    let kind: FormFieldKind
    let limit: Int

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(RFFont.regular(14))
                .foregroundStyle(RFColor.tuna)
                .frame(height: 20, alignment: .leading)

            TextField("", text: $text)
                .font(RFFont.bold(16))
                .foregroundStyle(focused ? RFColor.cornflowerBlue : RFColor.blackRussian)
                .keyboardType(keyboardType)
                .focused($focused)
                .padding(.horizontal, 10)
                .frame(width: 294, height: 44)
                .background(RFColor.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focused ? RFColor.cornflowerBlue : RFColor.hawkesBlue, lineWidth: 2)
                )
                .onChange(of: text) { value in
                    let filtered = filter(value)
                    if filtered != value { text = filtered }
                }
        }
        .frame(width: 294, height: 64, alignment: .topLeading)
    }

    private var keyboardType: UIKeyboardType {
        switch kind {
        case .text: .default
        case .integer: .numberPad
        case .decimal: .decimalPad
        }
    }

    private func filter(_ value: String) -> String {
        switch kind {
        case .text:
            return String(value.prefix(limit))
        case .integer:
            return String(value.filter(\.isNumber).prefix(limit))
        case .decimal:
            var result = value.filter { $0.isNumber || $0 == "." }
            if let firstDot = result.firstIndex(of: ".") {
                let afterDot = result.index(after: firstDot)
                result = String(result[..<afterDot]) + result[afterDot...].filter { $0 != "." }
            }
            return String(result.prefix(limit))
        }
    }
}
