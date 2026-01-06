//
//  AddMeasurementController.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/6/26.
//

import Foundation
import UIKit
import Firebase
import FirebaseAuth
protocol AddMeasurementControllerDelegate {
    func applyOptions()
    func fetchMeasurements() async throws

}
class AddMeasurementController: UIViewController {
    var delegate: AddMeasurementControllerDelegate?
    let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    let db = Firestore.firestore()
    

    override func viewDidLoad() {
        super.viewDidLoad()
    
        navigationItem.title = "Add Measurement"
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(handleSave))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM d, yyyy"
        dateTextField.text = dateFormatter.string(from: Date())
        dateTextField.inputView = datePicker
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        
        setupUI()

    }
    
    @objc func dateChanged() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM d, yyyy"
        dateTextField.text = dateFormatter.string(from: datePicker.date)
    }
    
    @objc func doneDatePicker() {
        dateTextField.resignFirstResponder()
    }

    @objc private func handleSave() {
        let bodyWeight = Double(weightTextField.text ?? "")
        let muscleMass = Double(muscleTextField.text ?? "")
        let bodyFat = Double(fatTextField.text ?? "")
        let timestamp = datePicker.date.timeIntervalSince1970
        guard let uid = Auth.auth().currentUser?.uid else { return }
        impactFeedback.impactOccurred()
        let measurementsRef = db.collection("Users").document(uid).collection("Measurements").document()
        let id = measurementsRef.documentID
        db.collection("Users").document(uid).collection("Measurements").document(id).setData(["bodyWeight" : bodyWeight ?? NSNull(),
                                                                                              "muscleMass" : muscleMass ?? NSNull(),
                                                                                              "bodyFat" : bodyFat ?? NSNull(),
                                                                                              "timestamp" : "\(timestamp)",
                                                                                              "id": id])

        dismiss(animated: true, completion: {
            Task {
               do {
                   try await self.delegate?.fetchMeasurements()
                   self.delegate?.applyOptions()
               } catch {
                   print("Failed on dismissing add measurement controller: \(error)")
               }
            }
        })
    }
    
    let weightTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Body Weight LBS",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        textField.keyboardType = UIKeyboardType.decimalPad
        return textField
    }()
    
    let muscleTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Muscle Mass LBS",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        textField.keyboardType = UIKeyboardType.decimalPad
        return textField
    }()
    
    let fatTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Body Fat %",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        textField.keyboardType = UIKeyboardType.decimalPad
        return textField
    }()
    
    let dateTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Date",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = UIColor.clear
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        return textField
    }()
    
    let datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.maximumDate = Date() // Optional: prevent future dates
        return picker
    }()
    
    var calendarIcon: UIImageView = {
        let image = UIImage(systemName: "calendar")
        let imageView = UIImageView(image: image)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = Utilities.loadTheme()
        return imageView
    }()
    

    
    
    func setupUI() {
        let silverBackgroundView = UIView()
        silverBackgroundView.backgroundColor = Utilities.loadAppearanceTheme(property: "primary")
        silverBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(silverBackgroundView)
        silverBackgroundView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        silverBackgroundView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        silverBackgroundView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        silverBackgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        
        view.addSubview(weightTextField)
        weightTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12).isActive = true
        weightTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 12).isActive = true
        weightTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -12).isActive = true
        weightTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        view.addSubview(muscleTextField)
        muscleTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 12).isActive = true
        muscleTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -12).isActive = true
        muscleTextField.topAnchor.constraint(equalTo: weightTextField.bottomAnchor).isActive = true
        muscleTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        view.addSubview(fatTextField)
        fatTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 12).isActive = true
        fatTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -12).isActive = true
        fatTextField.topAnchor.constraint(equalTo: muscleTextField.bottomAnchor).isActive = true
        fatTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        view.addSubview(dateTextField)
        dateTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 12).isActive = true
        dateTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -12).isActive = true
        dateTextField.topAnchor.constraint(equalTo: fatTextField.bottomAnchor).isActive = true
        dateTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        view.addSubview(calendarIcon)
        calendarIcon.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        calendarIcon.centerYAnchor.constraint(equalTo: dateTextField.centerYAnchor).isActive = true
        calendarIcon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        calendarIcon.widthAnchor.constraint(equalToConstant: 22).isActive = true
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }

}
