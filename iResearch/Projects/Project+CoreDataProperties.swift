////
//  Project+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 13/06/2026.
//

public import Foundation
public import CoreData

public typealias ProjectCoreDataPropertiesSet = NSSet

extension Project {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Project> {
        return NSFetchRequest<Project>(entityName: "Project")
    }

    @NSManaged public var projectName: String?
    @NSManaged public var projectID: String?
    @NSManaged public var projectUUID: UUID?
    @NSManaged public var colorHex: String?
    @NSManaged public var participants: NSSet?

}

extension Project: Identifiable {}

extension Project {

    @objc(addParticipantsObject:)
    @NSManaged public func addToParticipants(_ value: Participant)

    @objc(removeParticipantsObject:)
    @NSManaged public func removeFromParticipants(_ value: Participant)

    @objc(addParticipants:)
    @NSManaged public func addToParticipants(_ values: NSSet)

    @objc(removeParticipants:)
    @NSManaged public func removeFromParticipants(_ values: NSSet)

}
