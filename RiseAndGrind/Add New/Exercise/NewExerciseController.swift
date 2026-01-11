//
//  NewExerciseController.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 10/6/21.
//

import UIKit
import FirebaseAuth
import Firebase
import FirebaseDatabase
import JGProgressHUD
import FirebaseStorage

//custom delegation
protocol NewExerciseControllerDelegate {
    func fetchExercises()
}


class NewExerciseController: UITableViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    var delegate: NewExerciseControllerDelegate?
    var sets = [String]()
    let userDefaults = UserDefaults.standard
    let db = Firestore.firestore()
    let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    var weight = [String]()
    var reps = [String]()
    
    var categories = [" "]
    var categoryStrings = [String]()
    
    var categoryCollectionReference: CollectionReference!
    
    var SCIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // creates title of files
        navigationItem.title = "Create Exercise"
        
        tableView.register(WeightRepsCell.self, forCellReuseIdentifier: WeightRepsCell.identifier)
        tableView.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        tableView.separatorColor =  Utilities.loadAppearanceTheme(property: "secondary")
        tableView.tableFooterView = UIView()
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Create", style: .plain, target: self, action: #selector(handleAdd))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        
        categoryCollectionReference = Firestore.firestore().collection("Category")
        fetchCategories()
        
        categorySelectorTextField.inputView = categoryPicker
        categoryPicker.delegate = self
        categoryPicker.dataSource = self
        
        notesTextView.delegate = self
        
        setupUI()
    }
    
    @objc private func handleAdd() {
        Task {
            do {
                try await performCreate()
            } catch {
                print("Error: \(error)")
                showError(title: "Error", message: "Failed to add exercise")
            }
        }
    }


    @objc private func performCreate() async throws {
        print("adding new exercise")
        impactFeedback.impactOccurred()
        guard let name = nameTextField.text, !name.isEmpty else {
            return showError(title: "Unable to add exercise", message: "Please fill in the name field.")
        }
        
        guard let categoryName = categorySelectorTextField.text, !categoryName.isEmpty else {
            return showError(title: "Unable to add exercise", message: "Please fill in the category field.")
        }
        
        if name.contains("/") {
            return showError(title: "Unable to Save", message: "/ is a reserved character. Try using \\ instead.")
        }
        let note = notesTextView.text == "Note" ? "" : notesTextView.text
        weight = []
        reps = []
        let timestamp = NSDate().timeIntervalSince1970
        let setCell: [WeightRepsCell] = self.tableView.visibleCells as? [WeightRepsCell] ?? []
        
        let db = Firestore.firestore()
        for cell in setCell {
            if cell.weightTextField.text == "" {
                weight.append("0")
            } else {
                weight.append(cell.weightTextField.text ?? "")
            }
            reps.append(cell.repsTextField.text ?? "-")
        }
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let querySnapshot = try await db.collection("Users").document(uid).collection("Category").whereField("name", isEqualTo: categoryName).getDocuments()
        guard let categoryDoc = querySnapshot.documents.first else {
            print("Category not found")
            return
        }
        let categoryId = categoryDoc.documentID

        let exercisesRef = db.collection("Users").document(uid).collection("Category").document(categoryId).collection("Exercises").document()
        let exerciseId = exercisesRef.documentID
        try await db.collection("Users").document(uid).collection("Category").document(categoryId).collection("Exercises").document(exerciseId).setData(["name" : name,
                                                                                                                                                   "category" : categoryName,
                                                                                                                                                   "location" : -1,
                                                                                                                                                   "timestamp" : "\(timestamp)",
                                                                                                                                                   "weight" : weight,
                                                                                                                                                   "reps" : reps,
                                                                                                                                                   "note" : note ?? "",
                                                                                                                                                   "hidden": false,
                                                                                                                                                   "id" : exerciseId])
        
        let analyticsRef = db.collection("Users").document(uid).collection("Category").document(categoryId).collection("Exercises").document(exerciseId).collection("Analytics").document()
        let analyticsId = analyticsRef.documentID
        try await db.collection("Users").document(uid).collection("Category").document(categoryId).collection("Exercises").document(exerciseId).collection("Analytics").document(analyticsId).setData([
                                                                                                     "timestamp" : "\(timestamp)",
                                                                                                     "weight" : weight,
                                                                                                     "reps" : reps,
                                                                                                     "id" : analyticsId
                                                                                                     ])

        
        dismiss(animated: true, completion: {
            self.delegate?.fetchExercises()
        })
    }
    
    @objc private func handleButtonPressed(sender:UIButton) {
        print("Plus button pressed")
        impactFeedback.impactOccurred()
        // add animation to the button
        Utilities.animateView(sender)
        sets.append("Set added")
        
        tableView.reloadData()
        let weightMetric = userDefaults.object(forKey: "weightMetric") 
        let setCell: [WeightRepsCell] = self.tableView.visibleCells as? [WeightRepsCell] ?? []
        for cell in setCell {
            if weightMetric as! Int == 0 {
                cell.weightTextField.attributedPlaceholder = NSAttributedString(string: "LBS",
                                                                                attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
            } else {
                cell.weightTextField.attributedPlaceholder = NSAttributedString(string: "KG",
                                                                                attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
            }
            
        }
        
    }
    
    
    
    func fetchCategories() {
        categoryStrings = []
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("Users").document(uid).collection("Category").getDocuments { (snapshot, error) in
            if let err = error {
                debugPrint("Error fetching categories: \(err)")
            } else {
                guard let snap = snapshot else { return }
                for document in snap.documents {
                    let data = document.data()
                    
                    let name = data["name"] as? String ?? "No category found"

                    self.categories.append(name)
                    self.categoryStrings.append(name)
                }
            }
            
        }
    }

    
    let nameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Title",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        return textField
    }()

    
    // create text field for category entry
    let categorySelectorTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Select Workout",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        textField.tintColor = UIColor.clear
        // enable autolayout, without this constraints wont load properly
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    // create category picker view
    let categoryPicker: UIPickerView = {
        let pickerView = UIPickerView()
        return pickerView
    }()
    
    var downIcon: UIImageView = {
        let imageView = UIImageView(image: #imageLiteral(resourceName: "down-arrow-icon"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        // alters the squashed look to make the image appear normal in the view, fixes aspect ratio
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.image = imageView.image?.withRenderingMode(.alwaysTemplate)
        imageView.tintColor = Utilities.loadTheme()
        return imageView
        
    }()
    
    // create text field for notes entry
    let notesTextView: UITextView = {
        let textView = UITextView()
        textView.text = "Note"
        textView.textColor = .lightGray
        textView.backgroundColor = Utilities.loadAppearanceTheme(property: "primary")
        textView.tintColor = Utilities.loadTheme()
        textView.font = UIFont.systemFont(ofSize: 17)
        textView.layer.borderWidth = 0.5;
        textView.layer.borderColor = Utilities.loadTheme().cgColor
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 5, bottom: 8, right: 5)
        textView.layer.cornerRadius = 8;
        textView.isScrollEnabled = true
        // enable autolayout, without this constraints wont load properly
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    let addButton: UIButton = {
        let button = UIButton()
        let color = Utilities.loadTheme()
        let appearanceTheme = UserDefaults.standard.object(forKey: "appearanceTheme") as? String
        button.backgroundColor = color
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        let image = UIImage(systemName: "plus", withConfiguration: symbolConfig)
        button.setImage(image, for: .normal)
        button.tintColor = appearanceTheme == "Light" ? .white : Utilities.loadAppearanceTheme(property: "primary")
        button.layer.cornerRadius = 8
        button.layer.borderColor = color.cgColor
        button.layer.borderWidth = 1
        button.addTarget(nil, action: #selector(handleButtonPressed(sender:)), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    
    
    func setupUI() {
        
        let header = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: 248))
        header.backgroundColor = Utilities.loadAppearanceTheme(property: "primary")

        let headerTextField = UITextField(frame: header.bounds)
        let workoutSC = UISegmentedControl(frame: header.bounds)
        let workoutTF = UITextField(frame: header.bounds)
        let button = UIButton(frame: header.bounds)
        //headerView.backgroundColor = .lightBlue
        header.addSubview(headerTextField)
        header.addSubview(workoutSC)
        header.addSubview(workoutTF)
        header.addSubview(button)
        
        
        
        header.addSubview(nameTextField)
        nameTextField.topAnchor.constraint(equalTo: headerTextField.topAnchor, constant: 12).isActive = true
        nameTextField.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        nameTextField.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        nameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        //nameTextField.widthAnchor.constraint(equalToConstant: 120).isActive = true
        
        // add and position deductible textfield element to the right of the nameLabel
        header.addSubview(categorySelectorTextField)
        categorySelectorTextField.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        categorySelectorTextField.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        categorySelectorTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor).isActive = true
        categorySelectorTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        header.addSubview(downIcon)
        downIcon.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        downIcon.centerYAnchor.constraint(equalTo: categorySelectorTextField.centerYAnchor).isActive = true
        downIcon.heightAnchor.constraint(equalToConstant: 15).isActive = true
        downIcon.widthAnchor.constraint(equalToConstant: 15).isActive = true
        
        // add and position deductible textfield element to the right of the nameLabel
        header.addSubview(notesTextView)
        notesTextView.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        notesTextView.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        notesTextView.topAnchor.constraint(equalTo: categorySelectorTextField.bottomAnchor, constant: 16).isActive = true
        notesTextView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        
        header.addSubview(addButton)
        addButton.topAnchor.constraint(equalTo: notesTextView.bottomAnchor, constant: 12).isActive = true
        addButton.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        addButton.heightAnchor.constraint(equalToConstant: 35).isActive = true
        addButton.widthAnchor.constraint(equalToConstant: 35).isActive = true
        
        
        tableView.tableHeaderView = header
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
    
    // create alert that will present an error, this can be used anywhere in the code to remove redundant lines of code
    private func showError(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
        present(alertController, animated: true, completion: nil)
        return
    }
    
    
}

