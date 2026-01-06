//
//  MeasurementsCell.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/6/26.
//


import UIKit

class MeasurementsCell: UITableViewCell {
    
    static let identifier = "MeasurementsCell"
    
    
    var bodyWeightIcon: UIImageView = {
        let image = UIImage(systemName: "scalemass.fill")
        let imageView = UIImageView(image: image)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = Utilities.loadTheme()
        return imageView
    }()
    
    let bodyWeight: UILabel = {
        let label = UILabel()
        label.text = "170.9 lbs"
        label.textColor = Utilities.loadAppearanceTheme(property: "text")
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        return label
    }()
    
    var muscleMassIcon: UIImageView = {
        let image = UIImage(systemName: "dumbbell.fill")
        let imageView = UIImageView(image: image)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = Utilities.loadTheme()
        return imageView
    }()
    
    let muscleMass: UILabel = {
        let label = UILabel()
        label.text = "58.7 lbs"
        label.textColor = Utilities.loadAppearanceTheme(property: "text")

        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        return label
    }()
    
    var bodyFatIcon: UIImageView = {
        let image = UIImage(systemName: "figure.stand")
        let imageView = UIImageView(image: image)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = Utilities.loadTheme()
        return imageView
    }()
    
    let bodyFat: UILabel = {
        let label = UILabel()
        label.text = "10.5%"
        label.textColor = Utilities.loadAppearanceTheme(property: "text")
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        return label
    }()
    
    
    // create custom label for updated label
    let updateLabel: UILabel = {
        let label = UILabel()
        //label.font = UIFont.boldSystemFont(ofSize: 10)
        label.font = UIFont.italicSystemFont(ofSize: 12)
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        //label.backgroundColor = .blue
        return label
    }()
    
    let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?){
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        // color of table view cell
        backgroundColor = .darkGray
        
        addSubview(cardView)
        cardView.topAnchor.constraint(equalTo: topAnchor, constant: 2).isActive = true
        cardView.leftAnchor.constraint(equalTo: leftAnchor, constant: 5).isActive = true
        cardView.rightAnchor.constraint(equalTo: rightAnchor, constant: -5).isActive = true
        cardView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2).isActive = true

        addSubview(bodyWeightIcon)
        bodyWeightIcon.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        bodyWeightIcon.leftAnchor.constraint(equalTo: leftAnchor, constant: 16).isActive = true
        bodyWeightIcon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        bodyWeightIcon.widthAnchor.constraint(equalToConstant: 22).isActive = true
    
        addSubview(bodyWeight)
        bodyWeight.leftAnchor.constraint(equalTo: bodyWeightIcon.rightAnchor, constant: 8).isActive = true
        bodyWeight.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        bodyWeight.widthAnchor.constraint(equalToConstant: 80).isActive = true

        
        addSubview(muscleMassIcon)
        muscleMassIcon.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        muscleMassIcon.leftAnchor.constraint(equalTo: bodyWeight.rightAnchor, constant: 16).isActive = true
        muscleMassIcon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        muscleMassIcon.widthAnchor.constraint(equalToConstant: 22).isActive = true
    
        addSubview(muscleMass)
        muscleMass.leftAnchor.constraint(equalTo: muscleMassIcon.rightAnchor, constant: 8).isActive = true
        muscleMass.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        muscleMass.widthAnchor.constraint(equalToConstant: 70).isActive = true

        
        addSubview(bodyFatIcon)
        bodyFatIcon.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        bodyFatIcon.leftAnchor.constraint(equalTo: muscleMass.rightAnchor, constant: 16).isActive = true
        bodyFatIcon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        bodyFatIcon.widthAnchor.constraint(equalToConstant: 22).isActive = true
    
        addSubview(bodyFat)
        bodyFat.leftAnchor.constraint(equalTo: bodyFatIcon.rightAnchor, constant: 8).isActive = true
        bodyFat.topAnchor.constraint(equalTo:topAnchor, constant: 10).isActive = true
        bodyFat.widthAnchor.constraint(equalToConstant: 60).isActive = true


        addSubview(updateLabel)
        updateLabel.leftAnchor.constraint(equalTo: leftAnchor, constant: 16).isActive = true
        updateLabel.topAnchor.constraint(equalTo: bodyWeightIcon.bottomAnchor, constant: 10).isActive = true
        updateLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10).isActive = true

        
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
}
