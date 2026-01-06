//
//  Measurements+UITableView.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/6/26.
//

import Foundation
import UIKit
import FirebaseAuth
import Firebase

extension MeasurementsController {
    
    // create footer that displays when there are no files in the table
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let label = UILabel()
        if measurementsContents.count == 0 {
            label.text = "Data points empty."
        }
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.contentMode = .scaleToFill
 
        return label
    }
    
    // create footer that is hidden when no rows are present
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return measurementsContents.count == 0 ? 150 : 0
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    // add some rows to the tableView
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return measurementsContents.count
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 36
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let label = IndentedLabel()
        label.text = "Data Points"
        label.backgroundColor = Utilities.loadTheme()
        label.textColor = .white
        label.font =  UIFont.systemFont(ofSize: 18)
        
        return label
    }
    
    // create some cells for the rows
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MeasurementsCell.identifier, for: indexPath) as! MeasurementsCell
        cell.bodyWeight.text = measurementsContents[indexPath.row].bodyWeight.map { String($0) + " lbs" } ?? "--"
        cell.muscleMass.text = measurementsContents[indexPath.row].muscleMass.map { String($0) + " lbs" } ?? "--"
        cell.bodyFat.text = measurementsContents[indexPath.row].bodyFat.map { String($0) + "%" } ?? "--"
        let formattedTimestamp = Utilities.timestampToFormattedDate(timeStamp: measurementsContents[indexPath.row].timeStamp, monthAbbrev: "MMMM")
        cell.updateLabel.text = "Logged: \(formattedTimestamp)"
        cell.cardView.backgroundColor = Utilities.loadAppearanceTheme(property: "primaryCell")
        cell.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        return cell
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") {  (_, _, completionHandler) in
            let measurement = self.measurementsContents[indexPath.row]
            let id = measurement.id
            guard let uid = Auth.auth().currentUser?.uid else { return }
            let deleteAction = UIAlertAction(title: "Delete Forever", style: .destructive) { action in
                self.db.collection("Users").document(uid).collection("Measurements").document(id).delete()
                self.measurementsContents.remove(at: indexPath.row)
                self.tableView.deleteRows(at: [indexPath], with: .automatic)
                self.populateChart()
            }
            
            // alert
            let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
            optionMenu.addAction(deleteAction)
            optionMenu.addAction(cancelAction)
            self.present(optionMenu, animated: true, completion: nil)
            completionHandler(true)

        }
        // change color of delete button
        deleteAction.backgroundColor = UIColor.red
        
        // this puts the action buttons in the row the user swipes so user can actually see the buttons to delete or edit
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
    
}
