//
//  Operation+CoreDataProperties.swift
//  iResearch
//
//  Created by Raul Correia on 04/09/2026.
//
//

public import Foundation
public import CoreData


public typealias OperationCoreDataPropertiesSet = NSSet

extension Operation {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Operation> {
        return NSFetchRequest<Operation>(entityName: "Operation")
    }

    @NSManaged public var operationUUID: Data?
    @NSManaged public var timestamp: Date?
    @NSManaged public var name: String?
    @NSManaged public var opcsCode: String?
    @NSManaged public var relOperationMVUK: MelodyValveUK?

}

extension Operation : Identifiable {

}
