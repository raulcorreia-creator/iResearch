//
//  Echo+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 01/08/2026.
//

public import Foundation
public import CoreData

public typealias EchoCoreDataPropertiesSet = NSSet

extension Echo {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Echo> {
        return NSFetchRequest<Echo>(entityName: "Echo")
    }

    @NSManaged public var echoUUID: UUID?
    @NSManaged public var timestamp: Date?
    @NSManaged public var date: Date?
    @NSManaged public var type: String?
    @NSManaged public var mvMeanGradient: Double
    @NSManaged public var mvPeakGradient: Double
    @NSManaged public var mvAnnulusSize: Double
    @NSManaged public var mrGrade: String?
    @NSManaged public var trGrade: String?
    @NSManaged public var trVelocity: Double
    @NSManaged public var ef: Double
    @NSManaged public var efDescriptive: String?
    @NSManaged public var rvFunction: String?
    @NSManaged public var lvotVelocity: Double
    @NSManaged public var notes: String?
    @NSManaged public var relEchoMVUK: MelodyValveUK?

}

extension Echo : Identifiable {

}
