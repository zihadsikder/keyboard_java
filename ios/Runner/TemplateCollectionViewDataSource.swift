// TemplateCollectionViewDataSource.swift
import UIKit

class TemplateCollectionViewDataSource: NSObject, UICollectionViewDataSource {
    private let templates: [TemplateModel]

    init(templates: [TemplateModel]) {
        self.templates = templates
        super.init()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return templates.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCell", for: indexPath) as! TemplateCollectionViewCell
        cell.configure(with: templates[indexPath.item])
        return cell
    }
}