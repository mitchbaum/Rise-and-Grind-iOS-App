//
//  NewCategoryController+UITableView.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 11/22/21.
//

import Foundation
import UIKit
import FirebaseAuth
import Firebase
import FirebaseDatabase

extension NewCategoryController {
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let renameCategoryController = RenameCategoryController()
        let navController = CustomNavigationController(rootViewController: renameCategoryController)
        renameCategoryController.delegate = self
        renameCategoryController.categoryId = self.categories[indexPath.row].id
        renameCategoryController.categoryNameTextField.text = self.categories[indexPath.row].name
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.custom{ context in return 200 }, .large()] // Set to medium (half height) and large (full screen)
            sheet.prefersGrabberVisible = true   // Show grabber at the top of the modal
            sheet.preferredCornerRadius = 16     // Optional: add corner radius
        }
        self.present(navController, animated: true, completion: nil)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    
    // create footer that displays when there are no files in the table
    override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let label = UILabel()
        if categories.count == 0 {
            label.text = "No Workouts added."
        }
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.contentMode = .scaleToFill
 
        return label
    }
    
    // create footer that is hidden when no rows are present
    override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return categories.count == 0 ? 150 : 0
    }
    
    // create some cells for the rows
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.identifier, for: indexPath) as! CategoryCell
//        let weight = sets[indexPath.row]
//        cell.weightLabel.text = weight
        let category = categories[indexPath.row]
        let textColor = Utilities.loadAppearanceTheme(property: "text")
        cell.nameLabel.text = category.name
        cell.selectionStyle = .none
        if category.hidden {
            cell.eyeImageView.isHidden = false
            cell.nameLabelLeftConstraint?.isActive = false
            cell.nameLabelLeftConstraint = cell.nameLabel.leftAnchor.constraint(equalTo: cell.eyeImageView.rightAnchor, constant: 8)
            cell.nameLabelLeftConstraint?.isActive = true
        } else {
            cell.eyeImageView.isHidden = true
            cell.nameLabelLeftConstraint?.isActive = false
            cell.nameLabelLeftConstraint = cell.nameLabel.leftAnchor.constraint(equalTo: cell.cardView.leftAnchor, constant: 12)
            cell.nameLabelLeftConstraint?.isActive = true
        }
        
        // appearance light/dark mode
        cell.nameLabel.textColor = textColor
        cell.cardView.backgroundColor = Utilities.loadAppearanceTheme(property: "primaryCell")
        cell.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        return cell
    }
    
    // height of each cell
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
    
    // add some rows to the tableView
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categories.count
    }
    
    // delete exercise set
    override func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { (_, _, completionHandler) in
            let categoryId = self.categories[indexPath.row].id
            guard let uid = Auth.auth().currentUser?.uid else { return }
            // remove the file from the tableView
            let deleteAction = UIAlertAction(title: "Delete Workout and Exercises Forever", style: .destructive) { action in
                self.categories.remove(at: indexPath.row)
                self.tableView.deleteRows(at: [indexPath], with: .automatic)
                self.db.collection("Users").document(uid).collection("Category").document(categoryId).delete()
                Task {
                    do {
                        try await self.delegate?.fetchCategories()
                    } catch {
                        print("Failed to fetch categories: \(error)")
                    }
                }
                
            }
            // alert
            let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
            optionMenu.addAction(deleteAction)
            optionMenu.addAction(cancelAction)
            self.present(optionMenu, animated: true, completion: nil)
        }
        // change color of delete button
        deleteAction.backgroundColor = UIColor.red
        
        // this puts the action buttons in the row the user swipes so user can actually see the buttons to delete or edit
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    // creates height of header
    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 36
    }

    
    // creates style of header
    override func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let label = IndentedLabel()
        // make headers refelct what goes information goes into the sections

        if section == 0 {
            label.text = "My Workouts"
        }
        
        label.backgroundColor = Utilities.loadTheme()
        label.textColor = .white
        label.font =  UIFont.systemFont(ofSize: 18)



        return label
    }
    
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        tableView.beginUpdates()
        let movedObject = categories[sourceIndexPath.row]
        categories.remove(at: sourceIndexPath.row)
        categories.insert(movedObject, at: destinationIndexPath.row)
        tableView.endUpdates()
        tableView.reloadData()

    }
    
    // removes editing icon to left of cell when reordering
    override func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    
    // removes indent to left of cell when reordering
    override func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool {
        return false
    }
    
    override func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let themeColor = Utilities.loadTheme()
        let categoryId = self.categories[indexPath.row].id
        let isHidden = self.categories[indexPath.row].hidden
        let docRef = self.db.collection("Users").document(uid).collection("Category").document(categoryId)
        let actionTitle = isHidden ? "Show" : "Hide"
        let action = UITableViewRowAction(style: isHidden ? .normal : .destructive, title: actionTitle) { (_, indexPath) in
            let hideAction = UIAlertAction(title: actionTitle + " Workout", style: isHidden ? .default : .destructive) { (action) in
                self.categories[indexPath.row].hidden = !isHidden
                docRef.updateData(["hidden" : !isHidden])
                self.tableView.reloadData()
            }
            let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
            optionMenu.addAction(hideAction)
            optionMenu.addAction(cancelAction)
            self.present(optionMenu, animated: true, completion: nil)

            
        }
        // change color of delete button
        action.backgroundColor = themeColor

        
        // this puts the action buttons in the row the user swipes so user can actually see the buttons to delete or edit
        return [action]
        


    }
    
}

