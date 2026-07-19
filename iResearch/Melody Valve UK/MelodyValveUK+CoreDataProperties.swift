//
//  MelodyValveUK+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 11/07/2026.
//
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
    @NSManaged public var mvrIndication: String?
    @NSManaged public var timestamp: Date?
    @NSManaged public var mvukUUID: UUID?
    @NSManaged public var projID: Int32
    @NSManaged public var relMVUKParticipant: Participant?
    @NSManaged public var relMVUKProject: Project?

}

extension MelodyValveUK : Identifiable {

}
