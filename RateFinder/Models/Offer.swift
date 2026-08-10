import CoreData
import Foundation

@objc(Offer)
public final class Offer: NSManagedObject { }

extension Offer {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Offer> {
        NSFetchRequest<Offer>(entityName: "Offer")
    }

    @NSManaged public var commission: Int64
    @NSManaged public var endDate: Date?
    @NSManaged public var identifier: String?
    @NSManaged public var isFav: Bool
    @NSManaged public var isRem: Bool
    @NSManaged public var loan: Int64
    @NSManaged public var name: String?
    @NSManaged public var payment: Float
    @NSManaged public var rate: Float
    @NSManaged public var refund: Int64
    @NSManaged public var startDate: Date?
    @NSManaged public var term: Int64

    public var displayName: String { name ?? "" }
}

extension Offer: Identifiable { }
