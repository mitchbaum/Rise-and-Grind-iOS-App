//
//  ExerciseModel.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 10/4/21.
//

import UIKit


struct Exercise {
    var id: String?
    var name: String?
    var category: String?
    var timeStamp: String?
    var location: Int?
    var weight: [Any]
    var reps: [Any]
    var note: String?
    var hidden: Bool?
    var linkedExercise: LinkedExercise?
}
