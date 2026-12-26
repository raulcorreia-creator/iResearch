//
//  Reintervention+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 01/08/2026.
//
//

public import Foundation
public import CoreData


public typealias ReinterventionCoreDataPropertiesSet = NSSet

extension Reintervention {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Reintervention> {
        return NSFetchRequest<Reintervention>(entityName: "Reintervention")
    }

    @NSManaged public var reinterventionUUID: UUID?
    @NSManaged public var timestamp: Date?
    @NSManaged public var date: Date?
    @NSManaged public var type: String?
    @NSManaged public var indication: String?
    @NSManaged public var notes: String?
    @NSManaged public var relReintervMVUK: MelodyValveUK?

}

extension Reintervention : Identifiable {

}
