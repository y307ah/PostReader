//
//  Model.swift
//  PostReader
//
//  created by Ярослав on 16.11.2026
//

import Foundation


struct ourModel: Identifiable, Codable {
    let userId: Int
    let id: Int
    var title: String
    var body: String
}

@MainActor
func findTasksByName(searchName: String, currentArray: [ourModel]) -> [ourModel] {
    var searching = searchName.trimmingCharacters(in: .whitespacesAndNewlines)
    
    var answerArray: [ourModel] = []
    
    for currentModel in currentArray {
        if searching != "" {
            if currentModel.title.localizedCaseInsensitiveContains(searching) {
                answerArray.append(currentModel)
            }
        } else {
            return currentArray
        }
    }
    return answerArray
}


let url = URL(string: "https://jsonplaceholder.typicode.com/posts")         // creating a URL with URL(string: ...) returns URL?
