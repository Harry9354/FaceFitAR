//
//  FirebaseService.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//
import FirebaseFirestore
import FirebaseAuth

class FirebaseService {

    let db = Firestore.firestore()

    func saveFilterUsage(filter: String) {

        guard let uid = Auth.auth().currentUser?.uid else { return }

        db.collection("filterUsage").addDocument(data: [
            "userId": uid,
            "filter": filter,
            "timestamp": Date()
        ])
    }
}
