//
//  HumanSubject+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 08/07/2026.
//
//

public import Foundation
public import CoreData


public typealias HumanSubjectCoreDataPropertiesSet = NSSet

extension HumanSubject {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<HumanSubject> {
        return NSFetchRequest<HumanSubject>(entityName: "HumanSubject")
    }

    @NSManaged public var timestamp: Date?
    @NSManaged public var humanUUID: UUID?
    @NSManaged public var firstName: String?
    @NSManaged public var midName: String?
    @NSManaged public var surname: String?
    @NSManaged public var dateOfBirth: Date?
    @NSManaged public var relHumPar: Participant?
    @NSManaged public var weight: Double
    @NSManaged public var height: Double


}

extension HumanSubject : Identifiable {

}
