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

    @NSManaged public var researchID: Int16
    @NSManaged public var timestamp: Date?
    @NSManaged public var sex: String?
    @NSManaged public var species: String?
    @NSManaged public var subspecies: String?
    @NSManaged public var relParRat: Rats?
    @NSManaged public var relParPro: NSSet?
    @NSManaged public var participantUUID: UUID?
    @NSManaged public var relParHum: HumanSubject?



}

extension Participant : Identifiable {

}
