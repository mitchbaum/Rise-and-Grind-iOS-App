//
//  RenameCategoryController.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/9/26.
//
import Foundation
import UIKit
import Firebase
import FirebaseAuth
protocol RenameCategoryControllerDelegate {
    func fetchCategories() async throws
}
class RenameCategoryController: UIViewController {
    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
    var delegate: RenameCategoryControllerDelegate?

    let db = Firestore.firestore()
    var categoryId: String = ""
    

    override func viewDidLoad() {
        super.viewDidLoad()
    
        navigationItem.title = "Rename Workout"
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(handleSave))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        
        setupUI()

    }
    

    @objc private func handleSave() {
        guard let categoryName = categoryNameTextField.text else { return }
        if categoryName == "" || categoryId == "" { return }
        guard let uid = Auth.auth().currentUser?.uid else { return }
        impactFeedback.impactOccurred()
        db.collection("Users").document(uid).collection("Category").document(categoryId).updateData(["name" : categoryName])

        dismiss(animated: true, completion: {
            Task {
               do {
                   try await self.delegate?.fetchCategories()
               } catch {
                   print("Failed on dismissing save new category name: \(error)")
               }
            }
        })
    }
    
    let categoryNameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Workout Title",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        return textField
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
        
        view.addSubview(categoryNameTextField)
        categoryNameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12).isActive = true
        categoryNameTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 12).isActive = true
        categoryNameTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -12).isActive = true
        categoryNameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true

    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }

}
