//
//  NewCategoryController.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 10/4/21.
//

import UIKit
import Firebase
import FirebaseStorage
import FirebaseDatabase
import FirebaseAuth


protocol newCategoryControllerDelegate {
    func fetchCategories() async throws
    func fetchExercises()
}

class NewCategoryController: UITableViewController, RenameCategoryControllerDelegate {
    let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    var delegate: newCategoryControllerDelegate?
    
    //create variable to reference the firebase data so we can read, wirte and update it
    let db = Firestore.firestore()
    
    var categories = [Cat]()

    var categoryCollectionReference: CollectionReference!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
    
        navigationItem.title = "Workout Manager"
        navigationItem.largeTitleDisplayMode = .never
        tableView.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        tableView.separatorColor =  Utilities.loadAppearanceTheme(property: "secondary")
        tableView.tableFooterView = UIView()
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(handleDone))
        
        categoryCollectionReference = Firestore.firestore().collection("Category")
        
        fetchCategories()
        setupUI()

    }
    
    @objc private func handleAdd(sender:UIButton) {
        if nameTextField.text == "" { return }
        guard let uid = Auth.auth().currentUser?.uid else { return }
        impactFeedback.impactOccurred()
        print("adding new category")
        let name = nameTextField.text!
        if name.contains("/") {
            return showError(title: "Unable to Save", message: "/ is a reserved character. Try using \\ instead.")
        }
        let catUid = db.collection("Category").document().documentID
        db.collection("Users").document(uid).collection("Category").document(catUid).setData(["name" : name,
                                                                                            "id" : catUid,
                                                                                            "location": -1,
                                                                                            "hidden": false])
        { (error) in
            if error != nil {
                print(error ?? "")
                self.showError(title: "Unable to Add", message: "Error")
                return
            }
        }
        self.fetchCategories()
        nameTextField.text = ""
                    
    }
    
    @objc private func handleDone() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let dispatchGroup = DispatchGroup()
        for (i, category) in categories.enumerated() {
            dispatchGroup.enter()
            db.collection("Users").document(uid).collection("Category").document(category.id).updateData(["location" : i]) { error in
                if let error = error {
                    print("Error updating category document's order: \(error)")
                }
                dispatchGroup.leave()
            }
        }
        dispatchGroup.notify(queue: .main) {
            self.dismiss(animated: true, completion: {
                Task {
                    do {
                        try await self.delegate?.fetchCategories()
                        self.delegate?.fetchExercises()
                    } catch {
                        print("Failed to fetch categories: \(error)")
                    }
                }
            })
        }
                    
    }
    
    func fetchCategories() {
        categories = []
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("Users").document(uid).collection("Category").getDocuments { (snapshot, error) in
            if let err = error {
                debugPrint("Error fetching categories: \(err)")
            } else {
                guard let snap = snapshot else { return }
                for document in snap.documents {
                    let data = document.data()
                    
                    let name = data["name"] as? String ?? "No category found"
                    let id = data["id"] as? String ?? "No id found"
                    let location = data["location"] as? Int ?? -1
                    let hidden = data["hidden"] as? Bool ?? false

                    
                    let newCategory = Cat(id: id, name: name, location: location, hidden: hidden)
                    self.categories.append(newCategory)
                    
                }
                self.categories.sort(by: {$0.location ?? -1 < $1.location ?? -1})
                self.tableView.reloadData()
            }
            
        }
    }
    
    override func setEditing(_ editing: Bool, animated: Bool) {
        super.setEditing(editing, animated: animated)
        tableView.setEditing(editing, animated: animated)
    }
    
    @objc func toggleEditing(sender:UISegmentedControl) {
        let isReordering = sender.selectedSegmentIndex == 1
        setEditing(isReordering, animated: true)
    }
    
    let nameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Workout Name",
                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        textField.textColor = Utilities.loadAppearanceTheme(property: "text")
        textField.tintColor = Utilities.loadTheme()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setLeftPaddingPoints(5)
        textField.setRightPaddingPoints(5)
        textField.addLine(position: .bottom, color: Utilities.loadTheme(), width: 0.5)
        return textField
    }()
    
    lazy var addButton: UIButton = {
        let button = UIButton()
        let appearanceTheme = UserDefaults.standard.object(forKey: "appearanceTheme") as? String
        let color = Utilities.loadTheme()
        button.backgroundColor = color
        button.setTitle("Add", for: .normal)
        button.setTitleColor(appearanceTheme == "Light" ? .white : Utilities.loadAppearanceTheme(property: "primary"), for: .normal)
        button.layer.cornerRadius = 10
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.addTarget(self, action: #selector(handleAdd(sender:)), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    lazy var reorderWorkoutsControl: UISegmentedControl = {
        let types = ["Swipe to Delete or Hide", "Reorder"]
        let sc = UISegmentedControl(items: types)
        let color = Utilities.loadTheme()
        let appearanceTheme = UserDefaults.standard.object(forKey: "appearanceTheme") as? String
        sc.selectedSegmentIndex = 0
        sc.overrideUserInterfaceStyle = .light
        sc.translatesAutoresizingMaskIntoConstraints = false
        sc.selectedSegmentTintColor = color
        // changes text color to black for selected button text
        sc.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: appearanceTheme == "Light" ? UIColor.white : Utilities.loadAppearanceTheme(property: "primary")], for: .selected)
        // changes text color to black for non selected button text
        sc.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Utilities.loadAppearanceTheme(property: "text")], for: .normal)
        
        sc.addTarget(self, action: #selector(toggleEditing(sender:)), for: .valueChanged)

        return sc
    }()
    
    
    private func setupUI() {
        let header = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: 120))
        header.backgroundColor = Utilities.loadAppearanceTheme(property: "primary")
        let headerTextField = UILabel(frame: header.bounds)
        header.addSubview(headerTextField)
        
        
        header.addSubview(nameTextField)
        nameTextField.topAnchor.constraint(equalTo: headerTextField.topAnchor, constant: 12).isActive = true
        nameTextField.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        nameTextField.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -82).isActive = true
        nameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        header.addSubview(addButton)
        addButton.topAnchor.constraint(equalTo: headerTextField.topAnchor, constant: 20).isActive = true
        addButton.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        addButton.heightAnchor.constraint(equalToConstant: 40).isActive = true
        addButton.widthAnchor.constraint(equalToConstant: 60).isActive = true
    
        header.addSubview(reorderWorkoutsControl)
        reorderWorkoutsControl.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 16).isActive = true
        reorderWorkoutsControl.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        reorderWorkoutsControl.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
    
        tableView.tableHeaderView = header
        
    }

    // create alert that will present an error, this can be used anywhere in the code to remove redundant lines of code
    func showError(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
        present(alertController, animated: true, completion: nil)
        return
    }
    
    func reorder() {
        if tableView.isEditing {
            tableView.isEditing = false
        } else {
            tableView.isEditing = true
        }
    }
    
}
