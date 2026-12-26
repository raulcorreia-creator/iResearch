//
//  MelodyValveUK+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 11/07/2026.
//

public import Foundation
public import CoreData

public typealias MelodyValveUKCoreDataPropertiesSet = NSSet

extension MelodyValveUK {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MelodyValveUK> {
        return NSFetchRequest<MelodyValveUK>(entityName: "MelodyValveUK")
    }

    @NSManaged public var primaryCondition: String?
    @NSManaged public var avsdType: String?
    @NSManaged public var ventricleBalance: String?
    @NSManaged public var mvrIndication: String?
    @NSManaged public var hospital: String?
    @NSManaged public var hospitalNumber: String?
    @NSManaged public var timestamp: Date?
    @NSManaged public var mvukUUID: UUID?
    @NSManaged public var projID: Int32
    @NSManaged public var relMVUKParticipant: Participant?
    @NSManaged public var relMVUKProject: Project?
    @NSManaged public var echos: NSSet?
    @NSManaged public var reinterventions: NSSet?
    @NSManaged public var preopVentilation: Bool
    @NSManaged public var preopECMO: Bool
    @NSManaged public var preopPAH: Bool
    @NSManaged public var dateOfSurgery: Date?
    @NSManaged public var ageAtSurgeryDays: Int16
    @NSManaged public var surgeryUrgency: String?
    @NSManaged public var sternotomyNumber: Int16
    @NSManaged public var valveName: String?
    @NSManaged public var valveSize: Double
    @NSManaged public var dilatedSize: Double
    @NSManaged public var fenestration: Bool
    @NSManaged public var bypassTime: Int16
    @NSManaged public var crossclampTime: Int16
    @NSManaged public var operations: NSSet?
}

// MARK: - Echo Accessors
extension MelodyValveUK {

    @objc(addEchosObject:)
    @NSManaged public func addToEchos(_ value: Echo)

    @objc(removeEchosObject:)
    @NSManaged public func removeFromEchos(_ value: Echo)

    @objc(addEchos:)
    @NSManaged public func addToEchos(_ values: NSSet)

    @objc(removeEchos:)
    @NSManaged public func removeFromEchos(_ values: NSSet)

}

// MARK: - Reintervention Accessors
extension MelodyValveUK {

    @objc(addReinterventionsObject:)
    @NSManaged public func addToReinterventions(_ value: Reintervention)

    @objc(removeReinterventionsObject:)
    @NSManaged public func removeFromReinterventions(_ value: Reintervention)

    @objc(addReinterventions:)
    @NSManaged public func addToReinterventions(_ values: NSSet)

    @objc(removeReinterventions:)
    @NSManaged public func removeFromReinterventions(_ values: NSSet)

}

extension MelodyValveUK : Identifiable {

}
