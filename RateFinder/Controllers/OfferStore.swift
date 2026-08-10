import CoreData
import Foundation
import UserNotifications

enum OfferSort: String, CaseIterable, Identifiable {
    case rate
    case loan
    case term
    case commission
    case payment
    case name

    var id: String { rawValue }

    var imageName: String { rawValue }
    var selectedImageName: String { "\(rawValue)_select" }

    var size: CGSize {
        switch self {
        case .rate: CGSize(width: 89, height: 50)
        case .loan: CGSize(width: 144, height: 50)
        case .term: CGSize(width: 64, height: 50)
        case .commission: CGSize(width: 102, height: 50)
        case .payment: CGSize(width: 133, height: 50)
        case .name: CGSize(width: 66, height: 50)
        }
    }
}

struct LoanCalculation: Equatable {
    let refund: Double
    let commission: Double
    let payment: Double
    let termUntil: Date

    static func calculate(loan: Double, term: Int64, rate: Float, now: Date = Date()) -> LoanCalculation? {
        guard loan >= 0, term >= 0, rate >= 0 else { return nil }
        let refund = loan + loan * Double(rate) / 100 * Double(term) * 200
        let payment = term == 0 ? .infinity : refund / Double(term)
        let endDate = Calendar.current.date(byAdding: .day, value: Int(term), to: now) ?? now
        return LoanCalculation(
            refund: refund,
            commission: refund - loan,
            payment: payment,
            termUntil: endDate
        )
    }
}

final class OfferStore: ObservableObject {
    let container: NSPersistentContainer
    @Published private(set) var offers: [Offer] = []
    @Published private(set) var lastError: String?

    private(set) var sort: OfferSort = .rate
    private(set) var ascending = false

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Offers")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.loadPersistentStores { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    self?.lastError = error.localizedDescription
                }
                self?.refresh()
            }
        }
    }

    var favorites: [Offer] { offers.filter(\.isFav) }

    func setSort(_ sort: OfferSort) {
        self.sort = sort
        refresh()
    }

    func setAscending(_ ascending: Bool) {
        self.ascending = ascending
        refresh()
    }

    func refresh() {
        let request = Offer.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: sort.rawValue, ascending: ascending)]
        do {
            offers = try container.viewContext.fetch(request)
        } catch {
            lastError = error.localizedDescription
            offers = []
        }
    }

    @discardableResult
    func add(
        isFavorite: Bool = false,
        isReminder: Bool,
        loan: Int64,
        name: String,
        rate: Float,
        refund: Int64,
        term: Int64,
        now: Date = Date()
    ) -> Offer {
        let offer = Offer(context: container.viewContext)
        offer.isFav = isFavorite
        apply(offer, isReminder: isReminder, loan: loan, name: name, rate: rate, refund: refund, term: term)
        offer.startDate = now
        offer.endDate = Calendar.current.date(byAdding: .day, value: Int(term), to: now)
        offer.identifier = UUID().uuidString
        save()
        if isReminder { scheduleNotifications(for: offer) }
        return offer
    }

    func update(
        _ offer: Offer,
        isReminder: Bool,
        loan: Int64,
        name: String,
        rate: Float,
        refund: Int64,
        term: Int64
    ) {
        apply(offer, isReminder: isReminder, loan: loan, name: name, rate: rate, refund: refund, term: term)
        let start = offer.startDate ?? Date()
        offer.endDate = Calendar.current.date(byAdding: .day, value: Int(term), to: start)
        save()
        isReminder ? scheduleNotifications(for: offer) : cancelNotifications(for: offer)
    }

    func toggleFavorite(_ offer: Offer) {
        offer.isFav.toggle()
        save()
    }

    func delete(_ offer: Offer) {
        cancelNotifications(for: offer)
        container.viewContext.delete(offer)
        save()
    }

    private func apply(
        _ offer: Offer,
        isReminder: Bool,
        loan: Int64,
        name: String,
        rate: Float,
        refund: Int64,
        term: Int64
    ) {
        offer.isRem = isReminder
        offer.loan = loan
        offer.name = name
        offer.rate = rate
        offer.refund = refund
        offer.term = term
        offer.commission = refund - loan
        offer.payment = term == 0 ? 0 : Float(refund) / Float(term)
    }

    private func save() {
        do {
            try container.viewContext.save()
            refresh()
        } catch {
            container.viewContext.rollback()
            lastError = error.localizedDescription
        }
    }

    private func scheduleNotifications(for offer: Offer) {
        guard let identifier = offer.identifier else { return }
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }

            let content = UNMutableNotificationContent()
            content.title = "RATE FINDER \(offer.displayName)"
            content.body = "Payment time tomorrow!"
            content.sound = .default

            let tomorrow = Date().addingTimeInterval(-24 * 60 * 60)
            let dailyComponents = Calendar.current.dateComponents([.day], from: tomorrow)
            let dailyTrigger = UNCalendarNotificationTrigger(dateMatching: dailyComponents, repeats: true)
            center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: dailyTrigger))

            let lastDate = Date().addingTimeInterval(24 * 60 * 60 * Double(offer.term - 1))
            let lastContent = content.mutableCopy() as? UNMutableNotificationContent ?? content
            lastContent.body = "Last payment time tomorrow!"
            let lastComponents = Calendar.current.dateComponents([.day, .month, .year], from: lastDate)
            let lastTrigger = UNCalendarNotificationTrigger(dateMatching: lastComponents, repeats: false)
            center.add(UNNotificationRequest(identifier: identifier, content: lastContent, trigger: lastTrigger))
        }
    }

    private func cancelNotifications(for offer: Offer) {
        guard let identifier = offer.identifier else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
