//
//  UIPickerView.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/4/26.
//

import UIKit

extension SettingsController {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return expiresDurations.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return expiresDurations[row].label
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        expiresTextField.text = expiresDurations[row].label
        currExpirationMs = expiresDurations[row].durationMs
        expiresTextField.resignFirstResponder()
    }
}
