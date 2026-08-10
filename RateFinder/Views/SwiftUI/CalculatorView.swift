import SwiftUI

struct CalculatorView: View {
    private enum Field: Hashable { case loan, term, rate }

    @State private var loan = ""
    @State private var term = ""
    @State private var rate = ""
    @State private var calculation: LoanCalculation?
    @FocusState private var focusedField: Field?

    var body: some View {
        ScrollView(showsIndicators: true) {
            VStack(spacing: 10) {
                Text("Preliminary calculate the refund amount")
                    .font(RFFont.bold(16))
                    .foregroundStyle(RFColor.blackRussian)
                    .padding(.top, 10)
                    .padding(.bottom, 10)

                calculatorCard

                resultRow(title: "Refund amount", value: refundText, valueColor: RFColor.cornflowerBlue, valueSize: 18)
                resultRow(title: "Commission", value: commissionText)
                resultRow(title: "Daily payment", value: paymentText)
                resultRow(title: "Term until", value: termText)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 20)
        }
        .background(RFColor.ghostWhite)
        .dismissKeyboardOnTap()
    }

    private var calculatorCard: some View {
        VStack(spacing: 13) {
            calculatorRow(
                label: "Loan\namount, $",
                text: $loan,
                field: .loan,
                decimal: false,
                limit: 10
            )
            calculatorRow(
                label: "Term (days)",
                text: $term,
                field: .term,
                decimal: false,
                limit: 9
            )
            calculatorRow(
                label: "Rate per day\n(%)",
                text: $rate,
                field: .rate,
                decimal: true,
                limit: 10
            )

            Button(action: calculate) {
                Image("calculate_button")
                    .resizable()
                    .frame(width: 295, height: 60)
            }
            .buttonStyle(.plain)
            .padding(.top, 15)
        }
        .padding(.top, 42)
        .frame(width: 342, height: 313, alignment: .top)
        .background(RFColor.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func calculatorRow(
        label: String,
        text: Binding<String>,
        field: Field,
        decimal: Bool,
        limit: Int
    ) -> some View {
        HStack(spacing: 0) {
            Text(label)
                .font(RFFont.regular(14))
                .foregroundStyle(RFColor.tuna)
                .lineLimit(2)
                .frame(width: 114, alignment: .leading)

            TextField("", text: text)
                .font(RFFont.bold(16))
                .foregroundStyle(focusedField == field ? RFColor.cornflowerBlue : RFColor.blackRussian)
                .keyboardType(decimal ? .decimalPad : .numberPad)
                .focused($focusedField, equals: field)
                .padding(.horizontal, 10)
                .frame(width: 180, height: 44)
                .background(RFColor.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focusedField == field ? RFColor.cornflowerBlue : RFColor.hawkesBlue, lineWidth: 2)
                )
                .onChange(of: text.wrappedValue) { value in
                    let filtered = filter(value, decimal: decimal, limit: limit)
                    if filtered != value { text.wrappedValue = filtered }
                }
        }
        .frame(width: 294, height: 44)
    }

    private func resultRow(
        title: String,
        value: String,
        valueColor: Color = RFColor.blackRussian,
        valueSize: CGFloat = 16
    ) -> some View {
        HStack {
            Text(title)
                .font(RFFont.regular(14))
                .foregroundStyle(RFColor.tuna)
            Spacer()
            Text(value)
                .font(RFFont.bold(valueSize))
                .foregroundStyle(valueColor)
        }
        .padding(.horizontal, 25)
        .frame(width: 342, height: 70)
        .background(RFColor.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var isInfiniteDisplay: Bool {
        guard let calculation else { return false }
        return String(format: "%.0f", calculation.refund).count > 14 || !calculation.refund.isFinite
    }

    private var refundText: String {
        guard let calculation else { return "" }
        return isInfiniteDisplay ? "$inf" : RFFormat.money(calculation.refund)
    }

    private var commissionText: String {
        guard let calculation else { return "" }
        return isInfiniteDisplay ? "$inf" : RFFormat.money(calculation.commission)
    }

    private var paymentText: String {
        guard let calculation else { return "" }
        return isInfiniteDisplay || !calculation.payment.isFinite ? "$inf" : RFFormat.money(calculation.payment)
    }

    private var termText: String {
        calculation.map { RFFormat.date($0.termUntil) } ?? ""
    }

    private func calculate() {
        focusedField = nil
        guard
            let loanValue = Double(loan.normalizedSpaces), loanValue >= 0,
            let termValue = Int64(term.normalizedSpaces), termValue >= 0,
            let rateValue = Float(rate.normalizedSpaces), rateValue >= 0
        else { return }
        calculation = LoanCalculation.calculate(loan: loanValue, term: termValue, rate: rateValue)
    }

    private func filter(_ value: String, decimal: Bool, limit: Int) -> String {
        var result = value.filter { $0.isNumber || (decimal && $0 == ".") }
        if decimal, let firstDot = result.firstIndex(of: ".") {
            let prefix = result[...firstDot]
            let suffix = result[result.index(after: firstDot)...].filter { $0 != "." }
            result = String(prefix + suffix)
        }
        return String(result.prefix(limit))
    }
}
