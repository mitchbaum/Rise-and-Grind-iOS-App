//
//  HomeController+UIPickerView.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 11/3/22.
//

import UIKit

extension HomeController {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return nonHiddenCategories.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard row < nonHiddenCategories.count else { return nil }
        return nonHiddenCategories[row].name
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        UserDefaults.standard.setValue(nonHiddenCategories[row].name, forKey: "selectedCategoryId")
        activeSegment = row
        workoutCategorySelectorTextField.text = nonHiddenCategories[row].name
        workoutCategorySelectorTextField.resignFirstResponder()
        navigationItem.leftBarButtonItems = populateBarBtnItems(side: "left")
        fetchExercises()
    }
    
    

}
