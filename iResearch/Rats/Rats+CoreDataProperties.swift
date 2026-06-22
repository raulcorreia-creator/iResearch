//
//  Rats+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 14/06/2026.
//
//

public import Foundation
public import CoreData


public typealias RatsCoreDataPropertiesSet = NSSet

extension Rats {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Rats> {
        return NSFetchRequest<Rats>(entityName: "Rats")
    }

    @NSManaged public var timestamp: Date?
    @NSManaged public var ratID: Int16
    @NSManaged public var ratUUID: UUID?
    @NSManaged public var bodyWeight: NSDecimalNumber?
    @NSManaged public var labID: String?
    @NSManaged public var researchID: Int16
    @NSManaged public var subspecies: String?
    @NSManaged public var relRatPar: Participant?

}

extension Rats : Identifiable {

}
