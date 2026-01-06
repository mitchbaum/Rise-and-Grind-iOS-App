//
//  CategoryCell.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 11/22/21.
//

import Foundation
import UIKit

class CategoryCell: UITableViewCell {
    
    static let identifier = "CategoryCell"
    var nameLabelLeftConstraint: NSLayoutConstraint?

    
    let nameLabel: UILabel = {
        let label = UILabel()
        label.text = "Name"
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    
    let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let eyeImageView: UIImageView = {
        let imageView = UIImageView(image: #imageLiteral(resourceName: "eye-off"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = imageView.image?.withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .lightGray
        imageView.clipsToBounds = true
        return imageView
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

        cardView.addSubview(eyeImageView)
        eyeImageView.leftAnchor.constraint(equalTo: cardView.leftAnchor, constant: 12).isActive = true
        eyeImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor).isActive = true
        eyeImageView.heightAnchor.constraint(equalToConstant: 15).isActive = true
        eyeImageView.widthAnchor.constraint(equalToConstant: 15).isActive = true

        cardView.addSubview(nameLabel)
        nameLabelLeftConstraint = nameLabel.leftAnchor.constraint(equalTo: eyeImageView.rightAnchor, constant: 8)
        nameLabelLeftConstraint?.isActive = true
        nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 10).isActive = true
        nameLabel.heightAnchor.constraint(equalToConstant: 35).isActive = true
        nameLabel.rightAnchor.constraint(equalTo: cardView.rightAnchor, constant: -90).isActive = true
        
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
