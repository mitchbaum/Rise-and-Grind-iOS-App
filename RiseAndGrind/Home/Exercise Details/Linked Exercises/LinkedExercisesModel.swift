//
//  LinkedCategoryModal.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/2/26.
//

import Foundation


struct LinkedExercise {
    var id: String?
    var exerciseId: String?
    var originCategoryId: String?
    var categories: [LinkedInfo]
}

struct LinkedInfo {
    var categoryId: String
    var location: Int
    var hidden: Bool
}

