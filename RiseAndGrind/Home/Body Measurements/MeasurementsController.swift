//
//  MeasurementsController.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/6/26.
//
import Foundation
import UIKit
import FirebaseAuth
import Firebase
import SwiftUI

class MeasurementsController: UIViewController, UITableViewDelegate, UITableViewDataSource, AddMeasurementControllerDelegate {
    
    private var lineGraphData = MeasurementsLineGraphData()
    private var lineGraphController: UIHostingController<LineGraph>?
    
    let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    let userDefaults = UserDefaults.standard
    let db = Firestore.firestore()
    
    var measurementsContents = [Measurement]()
    var graphData: [MeasurementsDataModel] = []
    var selectedChartType: String = "Weight" // Weight, Muscle, Fat
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Body Measurements"

        navigationItem.largeTitleDisplayMode = .never

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(handleOpenAddMeasurement)
        )
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Back", style: .plain, target: self, action: #selector(handleCancel))
        selectedChartType = userDefaults.object(forKey: "measurementsChartSelector") as? String ?? "Weight"
        // how the tableView variable gets the data from the contents array.
        tableView.dataSource = self
        tableView.delegate = self
        tableView.allowsSelection = false

        initialize()
    }
     
    func initialize() {
        Task {
           do {
               setupUI()
               try await fetchMeasurements()
               applyOptions()
           } catch {
               print("Failed to initialize workout controller: \(error)")
           }
        }
    }
    
    func applyOptions() {
        var typeText = ""
        if selectedChartType == "Weight" {
            typeText = "Body Weight"
        } else if selectedChartType == "Muscle" {
            typeText = "Muscle Mass"
        } else {
            typeText = "Body Fat %"
        }
        metricLabel.text = typeText
        yaxisLabel.text = "Month/Day/Year"
        lineGraphData.dataKey = selectedChartType
        populateChart()
    }
    
    public func populateChart() {
        graphData = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy" // Adjust based on your timestamp format
        for measurement in measurementsContents {
            let timeStampString = measurement.timeStamp
            let bodyWeight = measurement.bodyWeight
            let muscleMass = measurement.muscleMass
            let bodyFat = measurement.bodyFat
            let id = measurement.id
            // convert the Unix timestamp to a Date
            let timeStampDouble = Double(timeStampString)
            let date = Date(timeIntervalSince1970: timeStampDouble!)
            let dataModel = MeasurementsDataModel(id: id, bodyWeight: bodyWeight, muscleMass: muscleMass, bodyFat: bodyFat, createdAt: date)
            graphData.append(dataModel)
        }
        lineGraphData.list = graphData
    }
    
    // fetches the analytics of exercises from Firebase database
    func fetchMeasurements() async throws {
        print("fetching measurements")
        measurementsContents = []
        let db = Firestore.firestore()
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let documentRef = db.collection("Users").document(uid).collection("Measurements")
        do {
            let snapshot = try await documentRef.getDocuments()
            for document in snapshot.documents {
                let data = document.data()
                let id = data["id"] as? String ?? ""
                let timeStamp = data["timestamp"] as? String ?? ""
                let bodyWeight = data["bodyWeight"] as? Double ?? nil
                let muscleMass = data["muscleMass"] as? Double ?? nil
                let bodyFat = data["bodyFat"] as? Double ?? nil

                let measurement = Measurement(id: id, timeStamp: timeStamp, bodyWeight: bodyWeight, muscleMass: muscleMass, bodyFat: bodyFat)
                self.measurementsContents.append(measurement)
            }
            self.sortContents()
        } catch {
            debugPrint("Error fetching measurements: \(error)")
            throw error
        }
    }
    
    func sortContents() {
        measurementsContents.sort(by: {$0.timeStamp > $1.timeStamp })
        self.tableView.reloadData()
        populateChart()
    }
    
    @objc func handleOpenAddMeasurement() {
        impactFeedback.impactOccurred()
        let addMeasurementController = AddMeasurementController()
        let navController = CustomNavigationController(rootViewController: addMeasurementController)
        addMeasurementController.delegate = self
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.custom{ context in return 300 }, .large()] // Set to medium (half height) and large (full screen)
            sheet.prefersGrabberVisible = true   // Show grabber at the top of the modal
            sheet.preferredCornerRadius = 16     // Optional: add corner radius
        }
        self.present(navController, animated: true, completion: nil)
    }
    
    @objc func dataTypeChanged(sender:UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        var value: String
        switch index {
            case 0:
                value = "Weight"
            case 1:
                value = "Muscle"
            case 2:
                value = "Fat"
            default:
                value = "Weight"
        }
        selectedChartType = value
        self.userDefaults.setValue(value, forKey: "measurementsChartSelector") // Weight, Muscle, Fat
        self.applyOptions()
    }
    
    
    private let header: UIView = {
        let header = UIView()
        header.backgroundColor = Utilities.loadAppearanceTheme(property: "primary")
        header.translatesAutoresizingMaskIntoConstraints = false
        return header
    }()
    
    lazy var dataTypeControl: UISegmentedControl = {
        let color = Utilities.loadTheme()
        let activeSegment = UserDefaults.standard.object(forKey: "measurementsChartSelector") as? String ?? "Weight"
        let appearanceTheme = UserDefaults.standard.object(forKey: "appearanceTheme") as? String
        let types = ["Weight", "Muscle", "Fat"]
        let sc = UISegmentedControl(items: types)
        if activeSegment == "Weight" {
            sc.selectedSegmentIndex = 0
        } else if activeSegment == "Muscle" {
            sc.selectedSegmentIndex = 1
        } else {
            sc.selectedSegmentIndex = 2
        }
        sc.overrideUserInterfaceStyle = .light
        sc.translatesAutoresizingMaskIntoConstraints = false
        sc.selectedSegmentTintColor = color
        // changes text color to black for selected button text
        sc.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: appearanceTheme == "Light" ? UIColor.white : Utilities.loadAppearanceTheme(property: "primary")], for: .selected)
        // changes text color to black for non selected button text
        sc.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Utilities.loadAppearanceTheme(property: "text")], for: .normal)
        sc.addTarget(self, action: #selector(dataTypeChanged(sender:)), for: .valueChanged)

        return sc
    }()
    
    let tableView: UITableView = {
        let table = UITableView()
        table.register(MeasurementsCell.self, forCellReuseIdentifier: MeasurementsCell.identifier)
        table.separatorColor = Utilities.loadAppearanceTheme(property: "secondary")
        table.backgroundColor = Utilities.loadAppearanceTheme(property: "secondary")
        table.translatesAutoresizingMaskIntoConstraints = false
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    let metricLabel: UILabel = {
        let label = UILabel()
        label.text = "(weight)"
        label.font = UIFont.italicSystemFont(ofSize: 12)
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        //label.backgroundColor = .yellow
        return label
    }()
    
    let yaxisLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.italicSystemFont(ofSize: 12)
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        //label.backgroundColor = .yellow
        return label
    }()
    
    func setupUI() {
        
        view.addSubview(header)
        header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor).isActive = true
        header.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        header.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        
        header.addSubview(dataTypeControl)
        dataTypeControl.topAnchor.constraint(equalTo: header.topAnchor, constant: 12).isActive = true
        dataTypeControl.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 12).isActive = true
        dataTypeControl.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -12).isActive = true
        
        header.addSubview(metricLabel)
        metricLabel.topAnchor.constraint(equalTo: dataTypeControl.bottomAnchor, constant: 16).isActive = true
        metricLabel.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -16).isActive = true
        
        let lineGraphController = UIHostingController(rootView: MeasurementsLineGraph(data: lineGraphData))
        guard let lineGraph = lineGraphController.view else {
            return
        }
        header.addSubview(lineGraph)
        lineGraph.translatesAutoresizingMaskIntoConstraints = false
        lineGraph.topAnchor.constraint(equalTo: dataTypeControl.bottomAnchor, constant: 40).isActive = true
        lineGraph.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -16).isActive = true
        lineGraph.leftAnchor.constraint(equalTo: header.leftAnchor, constant: 16).isActive = true
        
        header.addSubview(yaxisLabel)
        yaxisLabel.topAnchor.constraint(equalTo: lineGraph.bottomAnchor, constant: 6).isActive = true
        yaxisLabel.rightAnchor.constraint(equalTo: header.rightAnchor, constant: -32).isActive = true
       
        header.bottomAnchor.constraint(equalTo: yaxisLabel.bottomAnchor, constant: 16).isActive = true
        
        view.addSubview(tableView)
        tableView.topAnchor.constraint(equalTo: header.bottomAnchor).isActive = true
        tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true

    }
    
    
    @objc private func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
}


