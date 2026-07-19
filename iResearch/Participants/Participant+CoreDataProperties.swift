//
//  Participant+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 14/06/2026.
//
//

public import Foundation
public import CoreData


public typealias ParticipantCoreDataPropertiesSet = NSSet

extension Participant {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Participant> {
        return NSFetchRequest<Participant>(entityName: "Participant")
    }

    @NSManaged public var researchID: Int32
    @NSManaged public var timestamp: Date?
    @NSManaged public var sex: String?
    @NSManaged public var species: String?
    @NSManaged public var subspecies: String?
    @NSManaged public var relParRat: NSSet?
    @NSManaged public var relParPro: NSSet?
    @NSManaged public var participantUUID: UUID?
    @NSManaged public var relParHum: HumanSubject?



}

// MARK: Generated accessors for relParRat
extension Participant {

    @objc(addRelParRatObject:)
    @NSManaged public func addToRelParRat(_ value: Rats)

    @objc(removeRelParRatObject:)
    @NSManaged public func removeFromRelParRat(_ value: Rats)

    @objc(addRelParRat:)
    @NSManaged public func addToRelParRat(_ values: NSSet)

    @objc(removeRelParRat:)
    @NSManaged public func removeFromRelParRat(_ values: NSSet)

}

extension Participant : Identifiable {

}
